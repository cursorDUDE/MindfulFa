/*
 * MindfulFa strict Pomodoro tests. Added to the Persian edition by Parsa (@Im_troller).
 *
 * Runs the real service, store, lock screen and accessibility hooks on Robolectric.
 */
package com.mindful.android.pomodoro

import android.accessibilityservice.AccessibilityService
import android.app.ActivityManager
import android.app.AlarmManager
import android.app.Application
import android.app.NotificationManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.media.AudioManager
import android.os.Looper
import android.provider.Settings
import android.view.View
import android.view.accessibility.AccessibilityNodeInfo
import android.view.accessibility.AccessibilityWindowInfo
import android.widget.Button
import android.widget.TextView
import com.mindful.android.R
import com.mindful.android.enums.PlatformFeatures
import com.mindful.android.models.Wellbeing
import com.mindful.android.services.accessibility.MindfulAccessibilityService
import com.mindful.android.utils.AppLanguage
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import org.robolectric.shadows.ShadowSettings
import org.robolectric.shadows.ShadowSystemClock
import java.io.File
import java.time.Duration

private const val INSTAGRAM = "com.instagram.android"
private const val TELEGRAM = "org.telegram.messenger"
private const val TIKTOK = "com.zhiliaoapp.musically"
private const val EDITOR = "com.example.editor"

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], application = Application::class, qualifiers = "w392dp-h851dp-xxhdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class PomodoroAndroidTest {
    private val app: Application get() = RuntimeEnvironment.getApplication()
    private var service: PomodoroService? = null

    private val config = PomodoroConfig(
        focusMinutes = 25,
        shortBreakMinutes = 5,
        longBreakMinutes = 15,
        roundsPerSet = 3,
        sets = 2,
        lockedApps = setOf(INSTAGRAM, TELEGRAM),
        breakAllowedApps = setOf(TELEGRAM),
    )

    private fun field(target: Any, name: String): Any? {
        val f = target.javaClass.getDeclaredField(name)
        f.isAccessible = true
        return f.get(target)
    }

    private fun setStatic(clazz: Class<*>, name: String, value: Any?) {
        val f = clazz.getDeclaredField(name)
        f.isAccessible = true
        f.set(if (java.lang.reflect.Modifier.isStatic(f.modifiers)) null else clazz.getDeclaredField("INSTANCE").get(null), value)
    }

    /** Drops cached state, like a fresh process would. */
    private fun forgetProcessState() {
        setStatic(PomodoroStore::class.java, "cached", null)
        setStatic(PomodoroStore::class.java, "loaded", false)
    }

    @Before
    fun setUp() {
        forgetProcessState()
        app.getSharedPreferences("mindful_pomodoro", Context.MODE_PRIVATE).edit().clear().commit()
        Settings.Global.putInt(app.contentResolver, Settings.Global.BOOT_COUNT, 1)
        ShadowSettings.setCanDrawOverlays(true)
        PomodoroService.appInForeground = false
        val pm = shadowOf(app.packageManager)
        for ((name, label) in listOf(INSTAGRAM to "Instagram", TELEGRAM to "Telegram", TIKTOK to "TikTok")) {
            pm.installPackage(PackageInfo().apply {
                packageName = name
                applicationInfo = ApplicationInfo().apply {
                    packageName = name
                    nonLocalizedLabel = label
                }
            })
        }
    }

    @After
    fun tearDown() {
        service?.onDestroy()
        service = null
        forgetProcessState()
    }

    // region helpers

    private fun startService(): PomodoroService {
        val controller = Robolectric.buildService(PomodoroService::class.java).create()
        val started = controller.get()
        started.onStartCommand(null, 0, 1)
        service = started
        settle(started)
        return started
    }

    private fun worker(s: PomodoroService) = (field(s, "worker") as android.os.HandlerThread).looper

    private fun settle(s: PomodoroService) {
        // Window pokes are debounced for 80 ms
        shadowOf(worker(s)).idleFor(Duration.ofMillis(100))
        shadowOf(Looper.getMainLooper()).idle()
        shadowOf(worker(s)).idle()
        shadowOf(Looper.getMainLooper()).idle()
    }

    private fun advance(s: PomodoroService, duration: Duration) {
        // Jump close to the target, then tick second by second like the device would
        val tail = if (duration > Duration.ofSeconds(3)) Duration.ofSeconds(3) else duration
        ShadowSystemClock.advanceBy(duration - tail)
        repeat(tail.seconds.toInt()) {
            shadowOf(worker(s)).idleFor(Duration.ofSeconds(1))
            shadowOf(Looper.getMainLooper()).idle()
        }
        settle(s)
    }

    private fun minutes(n: Long) = Duration.ofMinutes(n)

    private fun openApp(s: PomodoroService, name: String) {
        Thread.sleep(5)
        shadowOf(app.getSystemService(UsageStatsManager::class.java))
            .addEvent(name, System.currentTimeMillis(), UsageEvents.Event.MOVE_TO_FOREGROUND)
        advance(s, Duration.ofSeconds(2))
    }

    private fun drainActivities(): List<Intent> {
        val out = mutableListOf<Intent>()
        while (true) out.add(shadowOf(app).nextStartedActivity ?: break)
        return out
    }

    private fun homeSent() = drainActivities().any { it.categories?.contains(Intent.CATEGORY_HOME) == true }

    private fun overlay(s: PomodoroService) = field(s, "overlay") as PomodoroOverlay
    private fun overlayView(s: PomodoroService) = field(overlay(s), "view") as View?
    private fun overlayText(s: PomodoroService, id: Int) =
        overlayView(s)!!.findViewById<TextView>(id).text.toString()

    private fun notifications() = shadowOf(app.getSystemService(NotificationManager::class.java))
    private fun alertTitle(id: Int) =
        notifications().getNotification(id)?.extras?.getCharSequence("android.title")?.toString()

    private fun fa(id: Int) = AppLanguage.localized(app).getString(id)

    private fun phase() = PomodoroStore.snapshot(app)?.position?.segment?.type

    private fun leaveLockScreen(s: PomodoroService) {
        advance(s, Duration.ofSeconds(10))
        assertFalse(overlay(s).isShowing)
        drainActivities()
    }

    // endregion

    @Test
    fun startRejectsBadPlans() {
        assertEquals("noApps", PomodoroStore.start(app, PomodoroConfig()))
        assertEquals(
            "tooLong",
            PomodoroStore.start(app, config.copy(focusMinutes = 120, roundsPerSet = 8, sets = 6)),
        )
        assertTrue(PomodoroStore.setEnabled(app, false))
        assertEquals("disabled", PomodoroStore.start(app, config))
        PomodoroStore.setEnabled(app, true)
        assertNull(PomodoroStore.start(app, config))
        assertEquals("running", PomodoroStore.start(app, config))
    }

    @Test
    fun focusLocksBreakOpensAllowedAppsAndFocusLocksAgain() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        assertNotNull(shadowOf(s).lastForegroundNotification)

        // Focus: Instagram and Telegram are sent home and covered
        openApp(s, INSTAGRAM)
        assertTrue(homeSent())
        assertTrue(overlay(s).isShowing)
        assertEquals(fa(R.string.pomodoro_lock_focus_title), overlayText(s, R.id.pomodoro_lock_title))
        assertTrue(overlayText(s, R.id.pomodoro_lock_info).contains("Instagram"))
        leaveLockScreen(s)

        openApp(s, TELEGRAM)
        assertTrue(homeSent())
        leaveLockScreen(s)

        // Unlisted apps stay open
        openApp(s, EDITOR)
        assertFalse(homeSent())
        assertFalse(overlay(s).isShowing)

        // Short break: the allowed app opens, the others stay locked
        advance(s, minutes(25))
        assertEquals(PhaseType.SHORT_BREAK, phase())
        assertEquals(fa(R.string.pomodoro_alert_break_title), alertTitle(402))
        drainActivities()
        openApp(s, TELEGRAM)
        assertFalse(homeSent())
        assertFalse(overlay(s).isShowing)
        openApp(s, INSTAGRAM)
        assertTrue(homeSent())
        assertEquals(fa(R.string.pomodoro_lock_break_title), overlayText(s, R.id.pomodoro_lock_title))
        leaveLockScreen(s)

        // Short-video apps stay closed even during a break
        openApp(s, TIKTOK)
        assertTrue(homeSent())
        assertEquals(fa(R.string.pomodoro_lock_short_title), overlayText(s, R.id.pomodoro_lock_title))
        leaveLockScreen(s)

        // Sitting in Telegram when the break ends: forced back to work
        openApp(s, TELEGRAM)
        assertFalse(homeSent())
        advance(s, minutes(5))
        assertEquals(PhaseType.FOCUS, phase())
        assertEquals(fa(R.string.pomodoro_alert_focus_title), alertTitle(402))
        assertTrue(homeSent())
        assertEquals(fa(R.string.pomodoro_lock_focus_title), overlayText(s, R.id.pomodoro_lock_title))
    }

    @Test
    fun wholePlanRunsToCompletionAndCreditsEveryRound() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        val expected = config.segments()
        for ((index, segment) in expected.withIndex()) {
            val position = PomodoroStore.snapshot(app)!!.position!!
            assertEquals("segment $index", segment.type, position.segment.type)
            assertEquals(index, position.index)
            advance(s, Duration.ofMillis(position.remainingMs + 500))
        }
        assertNull(PomodoroStore.session(app))
        val result = PomodoroStore.lastResult(app)!!
        assertTrue(result.completed)
        assertEquals(6, result.focusDone)
        assertEquals(6, result.focusTotal)
        assertEquals(PomodoroStats(6, 150), PomodoroStore.todayStats(app))
        assertEquals(fa(R.string.pomodoro_complete_title), alertTitle(403))
        assertFalse(overlay(s).isShowing)
        // No alarm is left behind
        val alarms = shadowOf(app.getSystemService(AlarmManager::class.java))
        assertTrue(alarms.scheduledAlarms.isEmpty())
    }

    @Test
    fun alarmFiresAtTheEndOfEveryPhaseAndOneMinuteBeforeFocus() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        val alarms = shadowOf(app.getSystemService(AlarmManager::class.java))
        fun inMinutes() = alarms.scheduledAlarms.map {
            Math.round((it.triggerAtTime - System.currentTimeMillis()) / 60_000.0)
        }.sorted()
        assertEquals(listOf(25L), inMinutes())
        advance(s, minutes(25))
        assertEquals(listOf(4L, 5L), inMinutes())
        advance(s, minutes(4))
        assertEquals(fa(R.string.pomodoro_alert_warning_title), alertTitle(402))
    }

    @Test
    fun sessionSurvivesAProcessRestartAndReboot() {
        assertNull(PomodoroStore.start(app, config))
        var s = startService()
        advance(s, minutes(12))
        s.onDestroy()
        service = null
        forgetProcessState()
        Settings.Global.putInt(app.contentResolver, Settings.Global.BOOT_COUNT, 2)

        val snapshot = PomodoroStore.snapshot(app)!!
        assertTrue("time must not restart: ${snapshot.rawMs}", snapshot.rawMs >= 11 * 60_000L)
        s = startService()
        openApp(s, INSTAGRAM)
        assertTrue(homeSent())
    }

    @Test
    fun skippingABreakGoesStraightBackToLockedFocus() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        assertFalse("focus cannot be skipped", PomodoroStore.skipBreak(app))
        advance(s, minutes(26))
        assertTrue(PomodoroStore.skipBreak(app))
        PomodoroService.ensureRunning(app)
        settle(s)
        assertEquals(PhaseType.FOCUS, phase())
        openApp(s, TELEGRAM)
        assertTrue(homeSent())
    }

    @Test
    fun strictExitNeedsTheWaitAndTheSentenceAndIronHasNoExit() {
        assertNull(PomodoroStore.start(app, config))
        assertFalse("strict sessions cannot be switched off", PomodoroStore.setEnabled(app, false))
        assertFalse(PomodoroStore.endFlexible(app))
        assertEquals("tooSoon", PomodoroStore.confirmExit(app, PomodoroRules.EXIT_PHRASES[0]))
        assertTrue(PomodoroStore.requestExit(app))
        assertEquals("tooSoon", PomodoroStore.confirmExit(app, PomodoroRules.EXIT_PHRASES[0]))
        ShadowSystemClock.advanceBy(Duration.ofSeconds(61))
        assertEquals("phrase", PomodoroStore.confirmExit(app, "بسه دیگه"))
        assertNull(PomodoroStore.confirmExit(app, "ميخواهم تمرکزم را رها کنم"))
        assertNull(PomodoroStore.session(app))
        assertFalse(PomodoroStore.lastResult(app)!!.completed)

        assertNull(PomodoroStore.start(app, config.copy(strictness = Strictness.IRON)))
        assertFalse(PomodoroStore.requestExit(app))
        ShadowSystemClock.advanceBy(Duration.ofSeconds(61))
        assertEquals("forbidden", PomodoroStore.confirmExit(app, PomodoroRules.EXIT_PHRASES[0]))
        assertFalse(PomodoroStore.setEnabled(app, false))
        assertNotNull(PomodoroStore.session(app))
    }

    @Test
    fun flexibleSessionsCanBeEndedOrSwitchedOff() {
        val flexible = config.copy(strictness = Strictness.FLEXIBLE)
        assertNull(PomodoroStore.start(app, flexible))
        assertTrue(PomodoroStore.endFlexible(app))
        assertNull(PomodoroStore.session(app))
        assertNull(PomodoroStore.start(app, flexible))
        val s = startService()
        assertTrue(PomodoroStore.setEnabled(app, false))
        PomodoroService.ensureRunning(app)
        settle(s)
        assertNull(PomodoroStore.session(app))
        openApp(s, INSTAGRAM)
        assertFalse(homeSent())
    }

    @Test
    fun incomingCallIsNeverCovered() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        openApp(s, INSTAGRAM)
        assertTrue(overlay(s).isShowing)
        app.getSystemService(AudioManager::class.java).mode = AudioManager.MODE_RINGTONE
        advance(s, Duration.ofSeconds(2))
        assertFalse(overlay(s).isShowing)
        app.getSystemService(AudioManager::class.java).mode = AudioManager.MODE_NORMAL
    }

    @Test
    fun lockButtonClosesTheLockScreen() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        openApp(s, INSTAGRAM)
        drainActivities()
        val button = overlayView(s)!!.findViewById<Button>(R.id.pomodoro_lock_home)
        assertEquals(fa(R.string.pomodoro_back_home), button.text.toString())
        button.performClick()
        settle(s)
        assertTrue(homeSent())
        assertFalse(overlay(s).isShowing)
    }

    @Test
    fun doNotDisturbOnlyDuringFocus() {
        val manager = app.getSystemService(NotificationManager::class.java)
        notifications().setNotificationPolicyAccessGranted(true)
        assertNull(PomodoroStore.start(app, config.copy(dnd = true, strictness = Strictness.FLEXIBLE)))
        val s = startService()
        assertTrue(manager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL)
        advance(s, minutes(25))
        assertEquals(NotificationManager.INTERRUPTION_FILTER_ALL, manager.currentInterruptionFilter)
        advance(s, minutes(5))
        assertTrue(manager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL)
        PomodoroStore.endFlexible(app)
        PomodoroService.ensureRunning(app)
        settle(s)
        assertEquals(NotificationManager.INTERRUPTION_FILTER_ALL, manager.currentInterruptionFilter)
    }

    @Test
    fun accessibilityServiceSendsHomeAndShieldsShortVideos() {
        val a11y = Robolectric.buildService(MindfulAccessibilityService::class.java).create().get()
        val connect = MindfulAccessibilityService::class.java.getDeclaredMethod("onServiceConnected")
        connect.isAccessible = true
        connect.invoke(a11y)
        fun wellbeing() = field(a11y, "wellbeing") as Wellbeing
        assertFalse(PlatformFeatures.INSTAGRAM_REELS in wellbeing().blockedFeatures)

        assertNull(PomodoroStore.start(app, config))
        a11y.refreshPomodoro()
        val shielded = wellbeing()
        for (feature in listOf(
            PlatformFeatures.INSTAGRAM_REELS,
            PlatformFeatures.YOUTUBE_SHORTS,
            PlatformFeatures.FACEBOOK_REELS,
            PlatformFeatures.SNAPCHAT_SPOTLIGHT,
            PlatformFeatures.REDDIT_SHORTS,
        )) assertTrue("$feature", feature in shielded.blockedFeatures)
        assertEquals(-1L, shielded.allowedShortsTimeMs)

        val s = startService()
        val window = AccessibilityWindowInfo.obtain()
        shadowOf(window).setType(AccessibilityWindowInfo.TYPE_APPLICATION)
        shadowOf(window).setActive(true)
        shadowOf(window).setFocused(true)
        shadowOf(window).setRoot(AccessibilityNodeInfo.obtain().apply { packageName = INSTAGRAM })
        shadowOf(a11y).setWindows(listOf(window))
        PomodoroService.onWindowsChanged()
        advance(s, Duration.ofSeconds(2))
        assertTrue(
            AccessibilityService.GLOBAL_ACTION_HOME in shadowOf(a11y).globalActionsPerformed
        )
        assertTrue(overlay(s).isShowing)

        PomodoroStore.finish(app, completed = false)
        a11y.refreshPomodoro()
        assertFalse(PlatformFeatures.INSTAGRAM_REELS in wellbeing().blockedFeatures)
        a11y.onDestroy()
    }

    @Test
    fun emergencyPassOpensLockedAppsForFiveMinutesThenLocksAgain() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        openApp(s, INSTAGRAM)
        assertTrue(homeSent())
        leaveLockScreen(s)

        assertEquals("ok", bridge("pomodoroUseEmergency"))
        settle(s)
        assertEquals(2, PomodoroStore.emergencyPassesLeft(app))
        openApp(s, TELEGRAM)
        assertFalse(homeSent())
        assertFalse(overlay(s).isShowing)
        assertEquals("active", bridge("pomodoroUseEmergency"))
        assertEquals(2, PomodoroStore.emergencyPassesLeft(app))
        // With the shorts filter running, the notification counts the pass down
        val a11y = Robolectric.buildService(MindfulAccessibilityService::class.java).create().get()
        val connect = MindfulAccessibilityService::class.java.getDeclaredMethod("onServiceConnected")
        connect.isAccessible = true
        connect.invoke(a11y)
        advance(s, Duration.ofSeconds(2))
        val notification = notifications().getNotification(401)
        assertTrue(notification.extras.getCharSequence("android.text").toString().startsWith("خروج اضطراری"))
        a11y.onDestroy()
        drainActivities()

        // Short videos stay blocked during the pass
        openApp(s, TIKTOK)
        assertTrue(homeSent())
        leaveLockScreen(s)

        // An alarm wakes the service when the pass ends
        val alarms = shadowOf(app.getSystemService(AlarmManager::class.java))
        assertTrue(alarms.scheduledAlarms.any {
            it.triggerAtTime - System.currentTimeMillis() in 1L..PomodoroRules.PASS_MS
        })

        // Without the shorts filter a shorts app stays closed, pass or not
        openApp(s, INSTAGRAM)
        assertTrue(homeSent())
        assertEquals(
            View.GONE,
            overlayView(s)!!.findViewById<Button>(R.id.pomodoro_lock_emergency).visibility,
        )
        leaveLockScreen(s)

        // Still inside Telegram when the time is up: sent home again
        openApp(s, TELEGRAM)
        assertFalse(homeSent())
        advance(s, minutes(5))
        assertTrue(homeSent())
        assertTrue(overlay(s).isShowing)
        assertEquals(fa(R.string.pomodoro_pass_over_title), alertTitle(404))
        assertEquals(-1L, PomodoroStore.session(app)!!.passUntil)
        assertEquals(2, PomodoroStore.emergencyPassesLeft(app))
    }

    @Test
    fun threeEmergencyPassesADayInEveryModeAndTheyReturnAtMidnight() {
        assertEquals("notRunning", PomodoroStore.useEmergencyPass(app))
        assertNull(PomodoroStore.start(app, config.copy(strictness = Strictness.IRON)))
        repeat(3) {
            assertNull(PomodoroStore.useEmergencyPass(app))
            assertTrue(PomodoroStore.endEmergencyPass(app))
            assertFalse(PomodoroStore.endEmergencyPass(app))
            ShadowSystemClock.advanceBy(Duration.ofSeconds(1))
        }
        assertEquals(0, PomodoroStore.emergencyPassesLeft(app))
        assertEquals("noPass", PomodoroStore.useEmergencyPass(app))

        // A new session does not refill the quota
        PomodoroStore.finish(app, completed = false)
        assertNull(PomodoroStore.start(app, config))
        assertEquals("noPass", PomodoroStore.useEmergencyPass(app))

        app.getSharedPreferences("mindful_pomodoro", Context.MODE_PRIVATE).edit()
            .putLong("passUsedAt", System.currentTimeMillis() - 24 * 60 * 60_000L)
            .commit()
        assertEquals(3, PomodoroStore.emergencyPassesLeft(app))
        assertNull(PomodoroStore.useEmergencyPass(app))
        assertEquals(2, PomodoroStore.emergencyPassesLeft(app))
    }

    @Test
    fun emergencyPassSurvivesARebootAndKeepsCountingDown() {
        assertNull(PomodoroStore.start(app, config))
        ShadowSystemClock.advanceBy(minutes(3))
        assertNull(PomodoroStore.useEmergencyPass(app))
        forgetProcessState()
        // The wall clock is real in tests: move the saved start back to let 2 minutes pass
        val prefs = app.getSharedPreferences("mindful_pomodoro", Context.MODE_PRIVATE)
        val saved = JSONObject(prefs.getString("session", null)!!)
        saved.put("startWall", saved.getLong("startWall") - minutes(5).toMillis())
        prefs.edit().putString("session", saved.toString()).commit()
        Settings.Global.putInt(app.contentResolver, Settings.Global.BOOT_COUNT, 2)
        val left = PomodoroStore.snapshot(app)!!.passLeftMs
        assertTrue("$left", left in minutes(2).toMillis()..minutes(3).toMillis())
        ShadowSystemClock.advanceBy(minutes(4))
        assertEquals(0L, PomodoroStore.snapshot(app)!!.passLeftMs)
        assertTrue(PomodoroStore.expireEmergencyPass(app))
        assertFalse(PomodoroStore.expireEmergencyPass(app))
    }

    @Test
    fun lockScreenOffersTheEmergencyPassOnlyForLockedApps() {
        assertNull(PomodoroStore.start(app, config))
        val s = startService()
        openApp(s, TIKTOK)
        val button = { overlayView(s)!!.findViewById<Button>(R.id.pomodoro_lock_emergency) }
        assertEquals(View.GONE, button().visibility)
        leaveLockScreen(s)

        openApp(s, INSTAGRAM)
        drainActivities()
        assertEquals(View.VISIBLE, button().visibility)
        assertTrue(button().text.toString().contains("۳"))
        button().performClick()
        settle(s)
        assertFalse(overlay(s).isShowing)
        assertTrue(drainActivities().any { it.data?.toString() == "com.mindfulfa.android://open/pomodoro" })
        // Opening the app does not use the pass; that is confirmed inside
        assertEquals(3, PomodoroStore.emergencyPassesLeft(app))
    }

    @Test
    fun finishedSessionReportsItsResultBeforeTheServiceRecordsIt() {
        assertNull(PomodoroStore.start(app, config.copy(roundsPerSet = 1, sets = 1)))
        ShadowSystemClock.advanceBy(minutes(26))
        val status = JSONObject(bridge("pomodoroStatus") as String)
        assertFalse(status.has("session"))
        assertTrue(status.getJSONObject("result").getBoolean("completed"))
        assertEquals(1, status.getJSONObject("result").getInt("focusDone"))
    }

    @Test
    fun startNeedsTheThreeSpecialAccesses() {
        assertEquals("permissions", bridge("pomodoroStart", PomodoroJson.toJson(config).toString()))
    }

    private fun bridge(method: String, argument: Any? = null): Any? {
        var out: Any? = null
        PomodoroBridge.handle(app, MethodCall(method, argument), object : MethodChannel.Result {
            override fun success(result: Any?) {
                out = result
            }

            override fun error(code: String, message: String?, details: Any?) {
                throw AssertionError("$code $message")
            }

            override fun notImplemented() {
                throw AssertionError("not implemented: $method")
            }
        })
        return out
    }

    private fun shape(value: Any?): Any? = when (value) {
        is JSONObject -> value.keys().asSequence().toList().sorted()
            .associateWith { shape(value.get(it)) }

        is org.json.JSONArray -> "list"
        is Boolean -> "bool"
        is Int, is Long -> "int"
        is String -> "string"
        else -> value?.javaClass?.simpleName
    }

    /** The Dart side parses this exact document in its own tests. */
    @Test
    fun statusDocumentMatchesTheFlutterFixture() {
        assertNull(PomodoroStore.start(app, config))
        ShadowSystemClock.advanceBy(Duration.ofMinutes(27))
        assertTrue(PomodoroStore.requestExit(app))
        assertNull(PomodoroStore.useEmergencyPass(app))
        val status = JSONObject(bridge("pomodoroStatus") as String)
        File("../../build/pomodoro-test").apply { mkdirs() }.resolve("pomodoro_status.json").writeText(status.toString(2))
        val fixture = JSONObject(File("../../test/fixtures/pomodoro_status.json").readText())
        assertEquals(shape(fixture), shape(status))
    }

    /** Draws the lock screen for every reason in both languages. */
    @Test
    fun lockScreenRendersForEveryReason() {
        val out = File("../../build/pomodoro-test/screens").apply { mkdirs() }
        for (language in listOf("fa", "en")) {
            AppLanguage.set(app, language)
            for (reason in LockReason.entries) {
                val overlay = PomodoroOverlay(app) {}
                overlay.show(
                    LockContent(
                        INSTAGRAM, reason,
                        if (reason == LockReason.BREAK) PhaseType.SHORT_BREAK else PhaseType.FOCUS,
                        14 * 60_000L + 5_000L, 25 * 60_000L, 2, 6, passesLeft = 3,
                    )
                )
                val view = field(overlay, "view") as View
                view.alpha = 1f
                val width = 1176
                val height = 2553
                view.measure(
                    View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY),
                    View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY),
                )
                view.layout(0, 0, width, height)
                val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                view.draw(Canvas(bitmap))
                File(out, "lock-$language-${reason.name.lowercase()}.png").outputStream().use {
                    bitmap.compress(Bitmap.CompressFormat.PNG, 100, it)
                }
                assertFalse(view.findViewById<TextView>(R.id.pomodoro_lock_title).text.isEmpty())
                overlay.hide()
                assertFalse(overlay.isShowing)
            }
        }
        AppLanguage.set(app, "fa")
    }
}
