/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This file is pure Kotlin (no Android imports) so the timing and locking rules can
 * be unit tested on the JVM.
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

enum class PhaseType { FOCUS, SHORT_BREAK, LONG_BREAK }

enum class Strictness {
    /** The session can be ended at any moment (after a confirmation). */
    FLEXIBLE,

    /** Ending requires a 60 second cool-down and typing a sentence. */
    STRICT,

    /** No way out until the last focus round is over. Calls still work. */
    IRON;

    companion object {
        fun from(value: String?): Strictness =
            entries.firstOrNull { it.name.equals(value, ignoreCase = true) } ?: STRICT
    }
}

enum class LockReason {
    /** A locked app during a focus round. */
    FOCUS,

    /** A locked app that is not released during breaks. */
    BREAK,

    /** A short-video-only app. Closed for the whole session. */
    SHORT_VIDEO,

    /** An app with a short-video feed while the feed filter is not running. */
    UNFILTERED_SHORTS,

    /** Android settings or the package installer (anti-bypass). */
    SETTINGS,
}

data class Segment(
    val type: PhaseType,
    val startMs: Long,
    val durationMs: Long,
    /** 1-based set number. */
    val set: Int,
    /** 1-based focus round inside the set. */
    val round: Int,
) {
    val endMs: Long get() = startMs + durationMs
}

data class PomodoroConfig(
    val focusMinutes: Int = 25,
    val shortBreakMinutes: Int = 5,
    val longBreakMinutes: Int = 15,
    val roundsPerSet: Int = 3,
    val sets: Int = 2,
    val lockedApps: Set<String> = emptySet(),
    val breakAllowedApps: Set<String> = emptySet(),
    val strictness: Strictness = Strictness.STRICT,
    val lockSettings: Boolean = true,
    val dnd: Boolean = false,
) {
    fun sanitized() = copy(
        focusMinutes = focusMinutes.coerceIn(MIN_MINUTES, MAX_FOCUS_MINUTES),
        shortBreakMinutes = shortBreakMinutes.coerceIn(MIN_MINUTES, MAX_SHORT_BREAK_MINUTES),
        longBreakMinutes = longBreakMinutes.coerceIn(MIN_MINUTES, MAX_LONG_BREAK_MINUTES),
        roundsPerSet = roundsPerSet.coerceIn(1, MAX_ROUNDS),
        sets = sets.coerceIn(1, MAX_SETS),
        breakAllowedApps = breakAllowedApps.intersect(lockedApps),
    )

    /** 1-based number of the focus round a segment belongs to, across all sets. */
    fun focusNumber(segment: Segment): Int = (segment.set - 1) * roundsPerSet + segment.round

    /**
     * Full plan. A set ends with the long break instead of a short one, and nothing is
     * appended after the very last focus round.
     */
    fun segments(): List<Segment> {
        val result = ArrayList<Segment>()
        var cursor = 0L
        fun add(type: PhaseType, minutes: Int, set: Int, round: Int) {
            val duration = minutes * MINUTE_MS
            result.add(Segment(type, cursor, duration, set, round))
            cursor += duration
        }

        for (set in 1..sets) {
            for (round in 1..roundsPerSet) {
                add(PhaseType.FOCUS, focusMinutes, set, round)
                val lastRound = round == roundsPerSet
                val lastSet = set == sets
                if (!lastRound) {
                    add(PhaseType.SHORT_BREAK, shortBreakMinutes, set, round)
                } else if (!lastSet) {
                    add(PhaseType.LONG_BREAK, longBreakMinutes, set, round)
                }
            }
        }
        return result
    }

    val totalMs: Long get() = segments().lastOrNull()?.endMs ?: 0L
    val focusRounds: Int get() = roundsPerSet * sets

    fun isTooLong() = totalMs > MAX_TOTAL_MS

    companion object {
        const val MINUTE_MS = 60_000L
        const val MIN_MINUTES = 1
        const val MAX_FOCUS_MINUTES = 120
        const val MAX_SHORT_BREAK_MINUTES = 30
        const val MAX_LONG_BREAK_MINUTES = 60
        const val MAX_ROUNDS = 8
        const val MAX_SETS = 6
        const val MAX_TOTAL_MS = 12 * 60 * MINUTE_MS
    }
}

data class Position(
    val index: Int,
    val segment: Segment,
    val remainingMs: Long,
)

class PomodoroTimeline(val config: PomodoroConfig) {
    val segments: List<Segment> = config.segments()
    val totalMs: Long = segments.lastOrNull()?.endMs ?: 0L

    /** Returns null once the plan is over. */
    fun positionAt(elapsedMs: Long): Position? {
        val time = elapsedMs.coerceAtLeast(0L)
        val index = segments.indexOfFirst { time < it.endMs }
        if (index < 0) return null
        val segment = segments[index]
        return Position(index, segment, segment.endMs - time)
    }

    /** Number of focus rounds that are fully finished at [elapsedMs]. */
    fun completedFocus(elapsedMs: Long): Int =
        segments.count { it.type == PhaseType.FOCUS && it.endMs <= elapsedMs }
}

/**
 * Session time survives reboots and ignores wall-clock changes while the phone is on.
 */
data class SessionClock(
    val startWallMs: Long,
    val startElapsedMs: Long,
    val bootCount: Int,
    /** Largest elapsed value seen; time never moves backwards. */
    val lastSeenMs: Long = 0L,
) {
    fun isSameBoot(nowElapsedMs: Long, nowBootCount: Int): Boolean =
        if (bootCount >= 0 && nowBootCount >= 0) bootCount == nowBootCount
        else nowElapsedMs >= startElapsedMs

    fun elapsed(nowWallMs: Long, nowElapsedMs: Long, nowBootCount: Int): Long {
        val raw = if (isSameBoot(nowElapsedMs, nowBootCount)) nowElapsedMs - startElapsedMs
        else nowWallMs - startWallMs
        return maxOf(raw, lastSeenMs, 0L)
    }

    /** Re-anchor to the monotonic clock of the current boot. */
    fun rebased(nowWallMs: Long, nowElapsedMs: Long, nowBootCount: Int): SessionClock {
        val elapsed = elapsed(nowWallMs, nowElapsedMs, nowBootCount)
        return copy(
            startElapsedMs = nowElapsedMs - elapsed,
            bootCount = nowBootCount,
            lastSeenMs = elapsed,
        )
    }
}

/** App windows on screen. [primary] is the focused app. */
data class ScreenApps(
    val primary: String?,
    /** Other visible windows, e.g. the second half of split screen. */
    val others: List<String> = emptyList(),
    /** Picture-in-picture windows. */
    val pip: List<String> = emptyList(),
)

/** Picks the app to lock, ignoring windows that only flash by during a transition. */
class LockDecider {
    private val seenSince = HashMap<String, Long>()

    fun decide(
        screen: ScreenApps,
        nowMs: Long,
        rules: (String) -> LockReason?,
    ): Pair<String, LockReason>? {
        screen.primary?.let { app -> rules(app)?.let { return app to it } }
        val locked = screen.others.mapNotNull { app -> rules(app)?.let { app to it } }
        seenSince.keys.retainAll(locked.map { it.first }.toSet())
        return locked.firstOrNull { (app, _) ->
            nowMs - seenSince.getOrPut(app) { nowMs } >= SECONDARY_CONFIRM_MS
        }
    }

    companion object {
        const val SECONDARY_CONFIRM_MS = 700L
    }
}

object PomodoroRules {
    /** Apps that are nothing but a short-video feed. */
    val SHORT_VIDEO_APPS = setOf(
        "com.zhiliaoapp.musically",
        "com.zhiliaoapp.musically.go",
        "com.ss.android.ugc.trill",
        "com.ss.android.ugc.aweme",
        "com.kwai.video",
        "com.smile.gifmaker",
        "video.like",
        "video.like.lite",
        "in.mohalla.video",
        "com.eterno.shortvideos",
        "com.triller.droid",
        // Their reels cannot be filtered separately
        "com.instagram.lite",
        "com.facebook.lite",
    )

    /** Apps whose short-video part is filtered by the accessibility service. */
    val FILTERED_SHORTS_APPS = setOf(
        "com.instagram.android",
        "com.google.android.youtube",
        "com.snapchat.android",
        "com.facebook.katana",
        "com.reddit.frontpage",
    )

    fun evaluate(
        packageName: String,
        config: PomodoroConfig,
        phase: PhaseType,
        neverLock: Set<String>,
        settingsApps: Set<String>,
        shortsFilterActive: Boolean,
        /** An emergency pass opens the user's locked apps; every other rule stays. */
        onEmergencyPass: Boolean = false,
    ): LockReason? {
        if (packageName.isEmpty() || packageName in neverLock) return null

        if (config.lockSettings && shortsFilterActive && packageName in settingsApps) {
            // Without the accessibility service the user needs settings to turn it back on
            return LockReason.SETTINGS
        }
        if (packageName in SHORT_VIDEO_APPS) return LockReason.SHORT_VIDEO

        if (packageName in config.lockedApps && !onEmergencyPass) {
            if (phase == PhaseType.FOCUS) return LockReason.FOCUS
            if (packageName !in config.breakAllowedApps) return LockReason.BREAK
        }

        val hasShortsFeed = packageName in FILTERED_SHORTS_APPS ||
                packageName.contains(".android.youtube")
        if (!shortsFilterActive && hasShortsFeed) return LockReason.UNFILTERED_SHORTS

        return null
    }

    /** The sentence that has to be typed for an emergency exit (either language). */
    val EXIT_PHRASES = listOf("می‌خواهم تمرکزم را رها کنم", "I am giving up my focus")
    const val EXIT_COOL_DOWN_MS = 60_000L
    const val EXIT_WINDOW_MS = 10 * 60_000L

    /** Same quota as the emergency pause of the main app blocker. */
    const val DAILY_PASSES = 3
    const val PASS_MS = 5 * 60_000L

    fun normalizePhrase(value: String): String = value
        .replace('ي', 'ی')
        .replace('ك', 'ک')
        .filter { it.isLetterOrDigit() }
        .lowercase()

    fun isExitPhrase(value: String): Boolean =
        normalizePhrase(value).let { typed -> EXIT_PHRASES.any { normalizePhrase(it) == typed } }
}
