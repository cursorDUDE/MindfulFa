/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.content.Context
import android.content.SharedPreferences
import android.os.SystemClock
import android.provider.Settings
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

data class ActiveSession(
    val config: PomodoroConfig,
    val clock: SessionClock,
    /** Time jumped over with "back to focus". */
    val skippedMs: Long = 0L,
    val creditedFocus: Int = 0,
    val announcedIndex: Int = -1,
    val warnedIndex: Int = -1,
    /** Session time at which the emergency exit was requested, or -1. */
    val exitRequestedAt: Long = -1L,
    /** Session time at which the running emergency pass ends, or -1. */
    val passUntil: Long = -1L,
)

data class PomodoroSnapshot(
    val session: ActiveSession,
    /** Time on the plan, including skipped breaks. */
    val timelineMs: Long,
    /** Real time since the session started. */
    val rawMs: Long,
    val position: Position?,
) {
    val isFinished: Boolean get() = position == null

    /** Time left of the emergency pass, 0 when none is running. */
    val passLeftMs: Long
        get() = (session.passUntil - rawMs).coerceIn(0L, PomodoroRules.PASS_MS)
}

data class PomodoroStats(val focusRounds: Int = 0, val focusMinutes: Int = 0)

data class PomodoroResult(
    val completed: Boolean,
    val focusDone: Int,
    val focusTotal: Int,
    val endedAtMs: Long,
)

/** Single source of truth for Pomodoro settings and the running session. */
object PomodoroStore {
    private const val PREFS = "mindful_pomodoro"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_CONFIG = "config"
    private const val KEY_SESSION = "session"
    private const val KEY_STATS = "stats"
    private const val KEY_RESULT = "lastResult"
    private const val KEY_PASS_USED_AT = "passUsedAt"
    private const val KEY_PASSES_LEFT = "passesLeft"
    private const val PERSIST_STEP_MS = 10_000L

    private var cached: ActiveSession? = null
    private var loaded = false

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun bootCount(context: Context): Int = runCatching {
        Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)
    }.getOrDefault(-1)

    // region Settings

    @Synchronized
    fun isEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_ENABLED, true)

    /** The feature cannot be switched off while a strict session is running. */
    @Synchronized
    fun setEnabled(context: Context, enabled: Boolean): Boolean {
        val running = session(context)
        if (!enabled && running != null) {
            if (running.config.strictness != Strictness.FLEXIBLE) return false
            finish(context, completed = false)
        }
        prefs(context).edit().putBoolean(KEY_ENABLED, enabled).apply()
        return true
    }

    @Synchronized
    fun loadConfig(context: Context): PomodoroConfig = runCatching {
        PomodoroJson.config(JSONObject(prefs(context).getString(KEY_CONFIG, "{}")!!))
    }.getOrDefault(PomodoroConfig())

    @Synchronized
    fun saveConfig(context: Context, config: PomodoroConfig) {
        prefs(context).edit()
            .putString(KEY_CONFIG, PomodoroJson.toJson(config.sanitized()).toString())
            .apply()
    }

    // endregion

    // region Session

    @Synchronized
    fun session(context: Context): ActiveSession? {
        if (!loaded) {
            cached = prefs(context).getString(KEY_SESSION, null)?.let {
                runCatching { PomodoroJson.session(JSONObject(it)) }.getOrNull()
            }
            loaded = true
        }
        return cached
    }

    private fun write(context: Context, session: ActiveSession?, sync: Boolean = false) {
        cached = session
        loaded = true
        val editor = prefs(context).edit()
        if (session == null) editor.remove(KEY_SESSION)
        else editor.putString(KEY_SESSION, PomodoroJson.toJson(session).toString())
        if (sync) editor.commit() else editor.apply()
    }

    /** Starts a new session. Returns null on success, otherwise an error code. */
    @Synchronized
    fun start(context: Context, requested: PomodoroConfig): String? {
        if (!isEnabled(context)) return "disabled"
        session(context)?.let {
            if (snapshot(context)?.isFinished == false) return "running"
            finish(context, completed = true)
        }
        val config = requested.sanitized()
        if (config.lockedApps.isEmpty()) return "noApps"
        if (config.isTooLong()) return "tooLong"

        saveConfig(context, config)
        write(
            context,
            ActiveSession(
                config = config,
                clock = SessionClock(
                    startWallMs = System.currentTimeMillis(),
                    startElapsedMs = SystemClock.elapsedRealtime(),
                    bootCount = bootCount(context),
                ),
            ),
            sync = true,
        )
        prefs(context).edit().remove(KEY_RESULT).apply()
        return null
    }

    /** Current phase of the running session, or null when nothing is running. */
    @Synchronized
    fun snapshot(context: Context): PomodoroSnapshot? {
        var current = session(context) ?: return null
        val wall = System.currentTimeMillis()
        val elapsed = SystemClock.elapsedRealtime()
        val boot = bootCount(context)

        if (!current.clock.isSameBoot(elapsed, boot)) {
            current = current.copy(clock = current.clock.rebased(wall, elapsed, boot))
            write(context, current, sync = true)
        }

        val raw = current.clock.elapsed(wall, elapsed, boot)
        if (raw - current.clock.lastSeenMs >= PERSIST_STEP_MS) {
            current = current.copy(clock = current.clock.copy(lastSeenMs = raw))
            write(context, current)
        }

        val timeline = PomodoroTimeline(current.config)
        val time = raw + current.skippedMs
        val done = timeline.completedFocus(time)
        if (done > current.creditedFocus) {
            credit(context, done - current.creditedFocus, current.config.focusMinutes)
            current = current.copy(creditedFocus = done)
            write(context, current)
        }
        return PomodoroSnapshot(current, time, raw, timeline.positionAt(time))
    }

    /** True while there is a session that has not reached its end. */
    fun isRunning(context: Context): Boolean =
        session(context) != null && snapshot(context)?.isFinished == false

    @Synchronized
    fun update(context: Context, change: (ActiveSession) -> ActiveSession) {
        session(context)?.let { write(context, change(it)) }
    }

    /** Ends the running session and records the result. */
    @Synchronized
    fun finish(context: Context, completed: Boolean) {
        val current = session(context) ?: return
        // Credit any round that finished since the last tick
        val done = snapshot(context)?.let { PomodoroTimeline(it.session.config).completedFocus(it.timelineMs) }
            ?: current.creditedFocus
        val result = PomodoroResult(
            completed = completed,
            focusDone = done,
            focusTotal = current.config.focusRounds,
            endedAtMs = System.currentTimeMillis(),
        )
        write(context, null, sync = true)
        prefs(context).edit().putString(KEY_RESULT, PomodoroJson.toJson(result).toString()).apply()
    }

    /** Ending a break early is always allowed, it only adds focus. */
    @Synchronized
    fun skipBreak(context: Context): Boolean {
        val snapshot = snapshot(context) ?: return false
        val position = snapshot.position ?: return false
        if (position.segment.type == PhaseType.FOCUS) return false
        update(context) { it.copy(skippedMs = it.skippedMs + position.remainingMs) }
        return true
    }

    // endregion

    // region Leaving early

    @Synchronized
    fun endFlexible(context: Context): Boolean {
        val current = session(context) ?: return false
        if (current.config.strictness != Strictness.FLEXIBLE) return false
        finish(context, completed = false)
        return true
    }

    /** Starts the cool-down of a strict session. Returns false when exit is impossible. */
    @Synchronized
    fun requestExit(context: Context): Boolean {
        val snapshot = snapshot(context) ?: return false
        if (snapshot.session.config.strictness != Strictness.STRICT) return false
        if (exitCoolDownLeft(snapshot) == null) {
            update(context) { it.copy(exitRequestedAt = snapshot.rawMs) }
        }
        return true
    }

    /** Milliseconds left in the cool-down; 0 when the exit can be confirmed; null when not requested. */
    fun exitCoolDownLeft(snapshot: PomodoroSnapshot): Long? {
        val requested = snapshot.session.exitRequestedAt
        if (requested < 0) return null
        val waited = snapshot.rawMs - requested
        if (waited > PomodoroRules.EXIT_WINDOW_MS) return null
        return (PomodoroRules.EXIT_COOL_DOWN_MS - waited).coerceAtLeast(0L)
    }

    @Synchronized
    fun cancelExit(context: Context) {
        update(context) { it.copy(exitRequestedAt = -1L) }
    }

    @Synchronized
    fun confirmExit(context: Context, phrase: String): String? {
        val snapshot = snapshot(context) ?: return "notRunning"
        if (snapshot.session.config.strictness != Strictness.STRICT) return "forbidden"
        if (exitCoolDownLeft(snapshot) != 0L) return "tooSoon"
        if (!PomodoroRules.isExitPhrase(phrase)) return "phrase"
        finish(context, completed = false)
        return null
    }

    // endregion

    // region Emergency pass

    /** Passes left today. They come back at midnight, like the app blocker's ones. */
    @Synchronized
    fun emergencyPassesLeft(context: Context): Int {
        val prefs = prefs(context)
        val midnight = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        if (prefs.getLong(KEY_PASS_USED_AT, 0L) < midnight) return PomodoroRules.DAILY_PASSES
        return prefs.getInt(KEY_PASSES_LEFT, PomodoroRules.DAILY_PASSES)
            .coerceIn(0, PomodoroRules.DAILY_PASSES)
    }

    /** Opens the locked apps for a few minutes. Returns null on success, otherwise an error code. */
    @Synchronized
    fun useEmergencyPass(context: Context): String? {
        val snapshot = snapshot(context) ?: return "notRunning"
        if (snapshot.isFinished) return "notRunning"
        if (snapshot.passLeftMs > 0) return "active"
        val left = emergencyPassesLeft(context)
        if (left <= 0) return "noPass"

        prefs(context).edit()
            .putLong(KEY_PASS_USED_AT, System.currentTimeMillis())
            .putInt(KEY_PASSES_LEFT, left - 1)
            .commit()
        val session = snapshot.session
        write(
            context,
            session.copy(
                passUntil = snapshot.rawMs + PomodoroRules.PASS_MS,
                // A reboot can never rewind to before the pass started
                clock = session.clock.copy(lastSeenMs = snapshot.rawMs),
            ),
            sync = true,
        )
        return null
    }

    /** Locks everything again before the pass runs out. The pass stays used. */
    @Synchronized
    fun endEmergencyPass(context: Context): Boolean {
        val snapshot = snapshot(context) ?: return false
        if (snapshot.passLeftMs <= 0) return false
        write(context, snapshot.session.copy(passUntil = -1L), sync = true)
        return true
    }

    /** True exactly once, when a pass has just run out. */
    @Synchronized
    fun expireEmergencyPass(context: Context): Boolean {
        val snapshot = snapshot(context) ?: return false
        if (snapshot.session.passUntil < 0 || snapshot.passLeftMs > 0) return false
        write(context, snapshot.session.copy(passUntil = -1L), sync = true)
        return true
    }

    // endregion

    // region Stats

    private fun today(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    private fun statsJson(context: Context): JSONObject =
        runCatching { JSONObject(prefs(context).getString(KEY_STATS, "{}")!!) }.getOrDefault(JSONObject())

    private fun credit(context: Context, rounds: Int, minutes: Int) {
        val all = statsJson(context)
        val day = today()
        val entry = all.optJSONObject(day) ?: JSONObject()
        entry.put("rounds", entry.optInt("rounds") + rounds)
        entry.put("minutes", entry.optInt("minutes") + rounds * minutes)
        all.put(day, entry)

        // Keep the last month only
        val days = JSONArray(all.names()?.toString() ?: "[]")
        val sorted = (0 until days.length()).map { days.getString(it) }.sorted()
        sorted.dropLast(31).forEach { all.remove(it) }
        prefs(context).edit().putString(KEY_STATS, all.toString()).apply()
    }

    @Synchronized
    fun todayStats(context: Context): PomodoroStats {
        val entry = statsJson(context).optJSONObject(today()) ?: return PomodoroStats()
        return PomodoroStats(entry.optInt("rounds"), entry.optInt("minutes"))
    }

    @Synchronized
    fun lastResult(context: Context): PomodoroResult? = prefs(context).getString(KEY_RESULT, null)
        ?.let { runCatching { PomodoroJson.result(JSONObject(it)) }.getOrNull() }

    @Synchronized
    fun clearLastResult(context: Context) {
        prefs(context).edit().remove(KEY_RESULT).apply()
    }

    // endregion
}
