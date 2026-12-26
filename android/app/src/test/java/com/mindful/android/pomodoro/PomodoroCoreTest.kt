/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 */
package com.mindful.android.pomodoro

import com.mindful.android.pomodoro.PomodoroConfig.Companion.MINUTE_MS
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class PomodoroCoreTest {
    private val instagram = "com.instagram.android"
    private val telegram = "org.telegram.messenger"
    private val game = "com.example.game"
    private val settings = "com.android.settings"
    private val launcher = "com.android.launcher3"

    private val config = PomodoroConfig(
        lockedApps = setOf(instagram, telegram, game),
        breakAllowedApps = setOf(instagram, telegram),
    )

    private fun rule(
        app: String,
        phase: PhaseType,
        config: PomodoroConfig = this.config,
        filter: Boolean = true,
    ) = PomodoroRules.evaluate(app, config, phase, setOf(launcher), setOf(settings), filter)

    private fun minutes(list: List<Segment>) = list.map { it.durationMs / MINUTE_MS }

    @Test
    fun theLongBreakReplacesTheShortOneAfterTheThirdRound() {
        val segments = PomodoroConfig().segments()
        assertEquals(listOf<Long>(25, 5, 25, 5, 25, 15, 25, 5, 25, 5, 25), minutes(segments))
        assertEquals(PhaseType.LONG_BREAK, segments[5].type)
        assertEquals(85 * MINUTE_MS, segments[5].startMs)
        assertEquals(PhaseType.FOCUS, segments.last().type)
        assertEquals(185 * MINUTE_MS, PomodoroConfig().totalMs)
    }

    @Test
    fun plansSavedWithTheOldExtraBreakNoLongerHaveIt() {
        val saved = PomodoroJson.config(JSONObject("""{"breakBeforeLongBreak":true,"sets":2}"""))
        assertEquals(PomodoroConfig().segments(), saved.segments())
    }

    @Test
    fun singleRoundHasNoBreaks() {
        assertEquals(listOf<Long>(25), minutes(PomodoroConfig(roundsPerSet = 1, sets = 1).segments()))
    }

    @Test
    fun timelinePositionsAndBoundaries() {
        val timeline = PomodoroTimeline(PomodoroConfig())
        assertEquals(PhaseType.FOCUS, timeline.positionAt(0)!!.segment.type)
        assertEquals(1, timeline.positionAt(25 * MINUTE_MS - 1)!!.remainingMs)
        assertEquals(PhaseType.SHORT_BREAK, timeline.positionAt(25 * MINUTE_MS)!!.segment.type)
        assertEquals(PhaseType.FOCUS, timeline.positionAt(30 * MINUTE_MS)!!.segment.type)
        assertEquals(PhaseType.LONG_BREAK, timeline.positionAt(95 * MINUTE_MS)!!.segment.type)
        assertNull(timeline.positionAt(timeline.totalMs))
        assertEquals(0, timeline.completedFocus(25 * MINUTE_MS - 1))
        assertEquals(1, timeline.completedFocus(25 * MINUTE_MS))
        assertEquals(6, timeline.completedFocus(timeline.totalMs))
    }

    @Test
    fun focusNumbersContinueAcrossSets() {
        val config = PomodoroConfig()
        val focus = config.segments().filter { it.type == PhaseType.FOCUS }
        assertEquals((1..6).toList(), focus.map(config::focusNumber))
    }

    @Test
    fun valuesAreClamped() {
        val config = PomodoroConfig(
            focusMinutes = 0, shortBreakMinutes = 99, longBreakMinutes = -3,
            roundsPerSet = 100, sets = 0,
            lockedApps = setOf(game), breakAllowedApps = setOf(game, telegram),
        ).sanitized()
        assertEquals(1, config.focusMinutes)
        assertEquals(30, config.shortBreakMinutes)
        assertEquals(1, config.longBreakMinutes)
        assertEquals(8, config.roundsPerSet)
        assertEquals(1, config.sets)
        assertEquals(setOf(game), config.breakAllowedApps)
        assertTrue(PomodoroConfig(focusMinutes = 120, roundsPerSet = 8, sets = 6).isTooLong())
        assertFalse(PomodoroConfig().isTooLong())
    }

    @Test
    fun focusLocksEveryChosenApp() {
        listOf(instagram, telegram, game).forEach {
            assertEquals(LockReason.FOCUS, rule(it, PhaseType.FOCUS))
        }
        assertNull(rule("com.example.notes", PhaseType.FOCUS))
    }

    @Test
    fun breaksReleaseOnlyAllowedAppsAndNeverShortVideoApps() {
        listOf(PhaseType.SHORT_BREAK, PhaseType.LONG_BREAK).forEach { phase ->
            assertNull(rule(instagram, phase))
            assertNull(rule(telegram, phase))
            assertEquals(LockReason.BREAK, rule(game, phase))
            assertEquals(LockReason.SHORT_VIDEO, rule("com.zhiliaoapp.musically", phase))
            assertEquals(LockReason.SHORT_VIDEO, rule("com.instagram.lite", phase))
        }
    }

    @Test
    fun feedAppsAreClosedWhileTheShortsFilterIsOff() {
        assertEquals(
            LockReason.UNFILTERED_SHORTS,
            rule(instagram, PhaseType.SHORT_BREAK, filter = false)
        )
        assertEquals(
            LockReason.UNFILTERED_SHORTS,
            rule("com.google.android.youtube", PhaseType.FOCUS, filter = false)
        )
        assertEquals(
            LockReason.UNFILTERED_SHORTS,
            rule("app.revanced.android.youtube", PhaseType.SHORT_BREAK, filter = false)
        )
        assertNull(rule(telegram, PhaseType.SHORT_BREAK, filter = false))
    }

    @Test
    fun settingsAreLockedOnlyWhileTheFilterRuns() {
        assertEquals(LockReason.SETTINGS, rule(settings, PhaseType.SHORT_BREAK))
        // Otherwise the user could not switch accessibility back on
        assertNull(rule(settings, PhaseType.FOCUS, filter = false))
        assertNull(rule(settings, PhaseType.FOCUS, config.copy(lockSettings = false)))
    }

    @Test
    fun launcherAndEmptyNamesAreNeverLocked() {
        val everything = config.copy(lockedApps = setOf(launcher))
        assertNull(rule(launcher, PhaseType.FOCUS, everything))
        assertNull(rule("", PhaseType.FOCUS))
    }

    @Test
    fun primaryAppIsLockedImmediately() {
        val decider = LockDecider()
        val rules: (String) -> LockReason? = { if (it == game) LockReason.FOCUS else null }
        assertEquals(game to LockReason.FOCUS, decider.decide(ScreenApps(game), 0, rules))
        assertNull(decider.decide(ScreenApps("other"), 0, rules))
    }

    @Test
    fun secondaryWindowIsLockedOnlyWhenItStays() {
        val decider = LockDecider()
        val rules: (String) -> LockReason? = { if (it == game) LockReason.FOCUS else null }
        val split = ScreenApps("other", listOf(game))
        assertNull(decider.decide(split, 0, rules))
        assertNull(decider.decide(split, 300, rules))
        assertNotNull(decider.decide(split, 800, rules))
        // Gone for one check: the timer starts again
        assertNull(decider.decide(ScreenApps("other"), 900, rules))
        assertNull(decider.decide(split, 1000, rules))
    }

    @Test
    fun clockIgnoresWallTimeChangesUntilReboot() {
        val clock = SessionClock(startWallMs = 1_000_000, startElapsedMs = 50_000, bootCount = 7)
        // Wall clock jumps a day ahead while the phone stays on
        assertEquals(10_000, clock.elapsed(1_000_000 + 86_400_000, 60_000, 7))
        // After a reboot only the wall clock is left
        assertEquals(120_000, clock.elapsed(1_120_000, 5_000, 8))
        val rebased = clock.rebased(1_120_000, 5_000, 8)
        assertEquals(130_000, rebased.elapsed(0, 15_000, 8))
        // Time never runs backwards
        assertEquals(120_000, rebased.elapsed(0, 0, 8))
    }

    @Test
    fun exitCoolDownExpires() {
        fun snapshot(requested: Long, raw: Long) = PomodoroSnapshot(
            ActiveSession(config, SessionClock(0, 0, 1), exitRequestedAt = requested), raw, raw, null
        )
        assertNull(PomodoroStore.exitCoolDownLeft(snapshot(-1, 500)))
        assertEquals(60_000L, PomodoroStore.exitCoolDownLeft(snapshot(1000, 1000)))
        assertEquals(0L, PomodoroStore.exitCoolDownLeft(snapshot(1000, 61_000)))
        assertNull(PomodoroStore.exitCoolDownLeft(snapshot(1000, 1001 + 10 * MINUTE_MS)))
    }

    @Test
    fun exitPhraseAcceptsCommonKeyboards() {
        assertTrue(PomodoroRules.isExitPhrase("می‌خواهم تمرکزم را رها کنم"))
        assertTrue(PomodoroRules.isExitPhrase("مي خواهم تمركزم را رها كنم"))
        assertTrue(PomodoroRules.isExitPhrase("  I am giving up my focus. "))
        assertFalse(PomodoroRules.isExitPhrase("رها کنم"))
        assertFalse(PomodoroRules.isExitPhrase(""))
    }

    @Test
    fun clockTextUsesPersianDigitsAndRoundsUp() {
        assertEquals("\u2066۲۵:۰۰\u2069", PomodoroText.clock(25 * MINUTE_MS - 1, true))
        assertEquals("\u206600:01\u2069", PomodoroText.clock(1, false))
        assertEquals("\u20661:30:00\u2069", PomodoroText.clock(90 * MINUTE_MS, false))
    }

    @Test
    fun configAndSessionSurviveJson() {
        val original = config.copy(strictness = Strictness.IRON, dnd = true, sets = 3)
        assertEquals(original, PomodoroJson.config(JSONObject(PomodoroJson.toJson(original).toString())))
        val session = ActiveSession(original, SessionClock(1, 2, 3, 4), 5, 1, 2, 3, 6)
        assertEquals(session, PomodoroJson.session(JSONObject(PomodoroJson.toJson(session).toString())))
        assertEquals(PomodoroConfig(), PomodoroJson.config(JSONObject()))
    }

    @Test
    fun emergencyPassOpensOnlyTheUsersLockedApps() {
        val settings = "com.android.settings"
        fun rule(app: String, phase: PhaseType = PhaseType.FOCUS, filter: Boolean = true) =
            PomodoroRules.evaluate(
                app, config, phase, emptySet(), setOf(settings), filter, onEmergencyPass = true,
            )
        listOf(instagram, telegram, game).forEach {
            assertNull(rule(it))
            assertNull(rule(it, PhaseType.SHORT_BREAK))
        }
        assertEquals(LockReason.SHORT_VIDEO, rule("com.zhiliaoapp.musically"))
        assertEquals(LockReason.SETTINGS, rule(settings))
        assertEquals(LockReason.UNFILTERED_SHORTS, rule(instagram, filter = false))
    }
}
