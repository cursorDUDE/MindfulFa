/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import org.json.JSONArray
import org.json.JSONObject

internal object PomodoroJson {
    private fun JSONArray?.toStringSet(): Set<String> =
        if (this == null) emptySet()
        else (0 until length()).mapNotNull { optString(it).takeIf(String::isNotBlank) }.toSet()

    fun config(json: JSONObject): PomodoroConfig {
        val base = PomodoroConfig()
        return PomodoroConfig(
            focusMinutes = json.optInt("focusMinutes", base.focusMinutes),
            shortBreakMinutes = json.optInt("shortBreakMinutes", base.shortBreakMinutes),
            longBreakMinutes = json.optInt("longBreakMinutes", base.longBreakMinutes),
            roundsPerSet = json.optInt("roundsPerSet", base.roundsPerSet),
            sets = json.optInt("sets", base.sets),
            lockedApps = json.optJSONArray("lockedApps").toStringSet(),
            breakAllowedApps = json.optJSONArray("breakAllowedApps").toStringSet(),
            strictness = Strictness.from(json.optString("strictness", base.strictness.name)),
            lockSettings = json.optBoolean("lockSettings", base.lockSettings),
            dnd = json.optBoolean("dnd", base.dnd),
        ).sanitized()
    }

    fun toJson(config: PomodoroConfig): JSONObject = JSONObject()
        .put("focusMinutes", config.focusMinutes)
        .put("shortBreakMinutes", config.shortBreakMinutes)
        .put("longBreakMinutes", config.longBreakMinutes)
        .put("roundsPerSet", config.roundsPerSet)
        .put("sets", config.sets)
        .put("lockedApps", JSONArray(config.lockedApps.toList()))
        .put("breakAllowedApps", JSONArray(config.breakAllowedApps.toList()))
        .put("strictness", config.strictness.name)
        .put("lockSettings", config.lockSettings)
        .put("dnd", config.dnd)

    fun session(json: JSONObject) = ActiveSession(
        config = config(json.getJSONObject("config")),
        clock = SessionClock(
            startWallMs = json.getLong("startWall"),
            startElapsedMs = json.getLong("startElapsed"),
            bootCount = json.optInt("bootCount", -1),
            lastSeenMs = json.optLong("lastSeen"),
        ),
        skippedMs = json.optLong("skipped"),
        creditedFocus = json.optInt("credited"),
        announcedIndex = json.optInt("announced", -1),
        warnedIndex = json.optInt("warned", -1),
        exitRequestedAt = json.optLong("exitRequestedAt", -1L),
        passUntil = json.optLong("passUntil", -1L),
    )

    fun toJson(session: ActiveSession): JSONObject = JSONObject()
        .put("config", toJson(session.config))
        .put("startWall", session.clock.startWallMs)
        .put("startElapsed", session.clock.startElapsedMs)
        .put("bootCount", session.clock.bootCount)
        .put("lastSeen", session.clock.lastSeenMs)
        .put("skipped", session.skippedMs)
        .put("credited", session.creditedFocus)
        .put("announced", session.announcedIndex)
        .put("warned", session.warnedIndex)
        .put("exitRequestedAt", session.exitRequestedAt)
        .put("passUntil", session.passUntil)

    fun result(json: JSONObject) = PomodoroResult(
        completed = json.optBoolean("completed"),
        focusDone = json.optInt("focusDone"),
        focusTotal = json.optInt("focusTotal"),
        endedAtMs = json.optLong("endedAt"),
    )

    fun toJson(result: PomodoroResult): JSONObject = JSONObject()
        .put("completed", result.completed)
        .put("focusDone", result.focusDone)
        .put("focusTotal", result.focusTotal)
        .put("endedAt", result.endedAtMs)
}
