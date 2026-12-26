/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.accessibilityservice.AccessibilityService
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import android.view.KeyEvent
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.core.net.toUri
import com.mindful.android.MainActivity
import com.mindful.android.R
import com.mindful.android.enums.DndWakeLock
import com.mindful.android.helpers.device.NotificationHelper
import com.mindful.android.helpers.storage.SharedPrefsHelper
import com.mindful.android.services.accessibility.MindfulAccessibilityService
import com.mindful.android.utils.AppLanguage
import com.mindful.android.utils.Utils
import com.mindful.android.utils.appString

/**
 * Runs while a Pomodoro session is active: phase alerts, the countdown notification
 * and the strict app lock. It is independent of the normal app blocker, so pausing
 * that blocker cannot weaken a session.
 */
class PomodoroService : Service() {
    companion object {
        private const val TAG = "Mindful.PomodoroService"
        private const val TIMER_ID = 401
        private const val ALERT_ID = 402
        private const val COMPLETE_ID = 403
        private const val PASS_OVER_ID = 404
        private const val PHASE_ALARM = 4101
        private const val WARNING_ALARM = 4102
        private const val PASS_ALARM = 4103
        private const val CHANNEL_TIMER = "mindful.notification.channel.POMODORO_TIMER"
        private const val CHANNEL_ALERTS = "mindful.notification.channel.POMODORO_ALERTS"

        private const val TICK_MS = 1_000L
        private const val POKE_DELAY_MS = 80L
        private const val HOME_REPEAT_MS = 900L
        private const val LOCK_SCREEN_MS = 8_000L

        @Volatile
        private var instance: PomodoroService? = null

        /** True while MindfulFa's own screen is showing. */
        @Volatile
        var appInForeground = false

        /** Starts the service, or refreshes a running one, after any session change. */
        fun ensureRunning(context: Context) {
            val running = instance
            if (running != null && !running.stopped) {
                running.poke()
                return
            }
            if (PomodoroStore.session(context) == null) return
            try {
                ContextCompat.startForegroundService(
                    context, Intent(context, PomodoroService::class.java)
                )
            } catch (e: Exception) {
                Log.e(TAG, "Unable to start the Pomodoro service", e)
                SharedPrefsHelper.insertCrashLogToPrefs(context, e)
            }
        }

        /** A window changed somewhere; re-check the lock right away. */
        fun onWindowsChanged() {
            instance?.takeIf { !it.stopped }?.poke()
        }

        /** Whether the Pomodoro lock currently covers [packageName]. */
        fun isLocking(packageName: String): Boolean =
            instance?.takeIf { !it.stopped }?.lockReason(packageName) != null
    }

    private lateinit var worker: HandlerThread
    private lateinit var handler: Handler
    private lateinit var device: PomodoroDevice
    private lateinit var overlay: PomodoroOverlay
    private lateinit var wakeLock: PowerManager.WakeLock
    private val main = Handler(Looper.getMainLooper())
    private val decider = LockDecider()

    @Volatile
    private var stopped = false

    @Volatile
    private var screenOn = true

    @Volatile
    private var pokePending = false
    private var lastStartId = 0

    // Worker thread state
    private var notificationKey = ""
    private var alarmKey = ""
    private var lockedApp: String? = null
    private var lockedUntil = 0L
    private var lastHomeAt = 0L
    private var lastHomeWallAt = 0L
    private var dndOn: Boolean? = null

    private val tickRunnable = Runnable { tickAndSchedule() }
    private val pokeRunnable = Runnable {
        pokePending = false
        tickAndSchedule()
    }

    private val systemReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    screenOn = false
                    handler.post {
                        handler.removeCallbacks(tickRunnable)
                        hideLock()
                    }
                }

                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> {
                    screenOn = true
                    poke()
                }

                Intent.ACTION_TIME_CHANGED -> {
                    handler.post { alarmKey = "" }
                    poke()
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createChannels()
        worker = HandlerThread("mindful-pomodoro").apply { start() }
        handler = Handler(worker.looper)
        device = PomodoroDevice(applicationContext)
        overlay = PomodoroOverlay(this) { handler.post { lockedApp = null } }
        val power = getSystemService(PowerManager::class.java)
        wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "mindful:pomodoro")
            .apply { setReferenceCounted(false) }
        screenOn = power.isInteractive
        Utils.safelyRegisterReceiver(
            this,
            systemReceiver,
            IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_USER_PRESENT)
                addAction(Intent.ACTION_TIME_CHANGED)
            },
            false,
        )
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        lastStartId = startId
        val snapshot = PomodoroStore.snapshot(this)
        try {
            startForeground(TIMER_ID, timerNotification(snapshot))
        } catch (e: Exception) {
            Log.e(TAG, "Foreground start refused", e)
            SharedPrefsHelper.insertCrashLogToPrefs(this, e)
            stopSelf()
            return START_NOT_STICKY
        }
        stopped = false
        wakeLock.acquire(5_000L)
        MindfulAccessibilityService.instance?.refreshPomodoro()
        handler.post {
            notificationKey = ""
            alarmKey = ""
            tickAndSchedule()
        }
        return START_STICKY
    }

    private fun poke() {
        if (stopped || pokePending) return
        pokePending = true
        // Stay awake long enough to announce a phase change while the screen is off
        if (!screenOn) wakeLock.acquire(5_000L)
        handler.postDelayed(pokeRunnable, POKE_DELAY_MS)
    }

    private fun tickAndSchedule() {
        if (stopped) return
        handler.removeCallbacks(tickRunnable)
        try {
            tick()
        } catch (e: Exception) {
            Log.e(TAG, "Tick failed", e)
            SharedPrefsHelper.insertCrashLogToPrefs(this, e)
        }
        if (!stopped && screenOn) handler.postDelayed(tickRunnable, TICK_MS)
    }

    private fun tick() {
        val passOver = PomodoroStore.expireEmergencyPass(this)
        val snapshot = PomodoroStore.snapshot(this) ?: return shutdown()
        val position = snapshot.position ?: return complete()

        val wantDnd = snapshot.session.config.dnd && position.segment.type == PhaseType.FOCUS
        if (!wantDnd) applyDnd(false)
        announce(snapshot, position)
        if (wantDnd) applyDnd(true)
        if (passOver) alert(
            PASS_OVER_ID,
            appString(R.string.pomodoro_pass_over_title),
            appString(R.string.pomodoro_pass_over_info),
        )

        updateNotification(snapshot)
        scheduleAlarms(snapshot, position)
        if (screenOn) enforce(snapshot, position)
    }

    private fun complete() {
        applyDnd(false)
        PomodoroStore.finish(this, completed = true)
        val done = PomodoroStore.lastResult(this)?.focusDone ?: 0
        alert(
            COMPLETE_ID,
            appString(R.string.pomodoro_complete_title),
            appString(
                R.string.pomodoro_complete_info,
                PomodoroText.number(done, AppLanguage.isPersian(this))
            ),
        )
        shutdown()
    }

    private fun shutdown() {
        stopped = true
        handler.removeCallbacks(tickRunnable)
        handler.removeCallbacks(pokeRunnable)
        pokePending = false
        applyDnd(false)
        cancelAlarms()
        hideLock()
        MindfulAccessibilityService.instance?.refreshPomodoro()
        main.post {
            // A new session may have started in the meantime
            if (PomodoroStore.session(this) == null) {
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf(lastStartId)
            } else {
                stopped = false
                poke()
            }
        }
    }

    override fun onDestroy() {
        stopped = true
        instance = null
        runCatching { unregisterReceiver(systemReceiver) }
        handler.removeCallbacksAndMessages(null)
        worker.quitSafely()
        overlay.hide()
        if (PomodoroStore.session(this) == null) applyDnd(false)
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    override fun onBind(intent: Intent): IBinder? = null

    // region Phases

    private fun announce(snapshot: PomodoroSnapshot, position: Position) {
        val session = snapshot.session
        val segment = position.segment
        val persian = AppLanguage.isPersian(this)
        val minutes = PomodoroText.number(
            (segment.durationMs / PomodoroConfig.MINUTE_MS).toInt(), persian
        )

        if (position.index != session.announcedIndex) {
            val first = session.announcedIndex < 0
            PomodoroStore.update(this) { it.copy(announcedIndex = position.index) }
            if (first) return
            when (segment.type) {
                PhaseType.FOCUS -> alert(
                    ALERT_ID,
                    appString(R.string.pomodoro_alert_focus_title),
                    // Apps stay open while an emergency pass is still running
                    if (snapshot.passLeftMs > 0) appString(
                        R.string.pomodoro_notification_pass,
                        PomodoroText.clock(snapshot.passLeftMs, persian),
                    ) else appString(R.string.pomodoro_alert_focus_info),
                )

                PhaseType.SHORT_BREAK -> alert(
                    ALERT_ID,
                    appString(R.string.pomodoro_alert_break_title),
                    appString(R.string.pomodoro_alert_break_info, minutes),
                )

                PhaseType.LONG_BREAK -> alert(
                    ALERT_ID,
                    appString(R.string.pomodoro_alert_long_break_title),
                    appString(R.string.pomodoro_alert_long_break_info, minutes),
                )
            }
        } else if (segment.type != PhaseType.FOCUS &&
            session.warnedIndex != position.index &&
            segment.durationMs >= 2 * PomodoroConfig.MINUTE_MS &&
            position.remainingMs <= PomodoroConfig.MINUTE_MS
        ) {
            PomodoroStore.update(this) { it.copy(warnedIndex = position.index) }
            alert(
                ALERT_ID,
                appString(R.string.pomodoro_alert_warning_title),
                appString(R.string.pomodoro_alert_warning_info),
            )
        }
    }

    private fun applyDnd(on: Boolean) {
        if (dndOn == on) return
        dndOn = on
        val holder = SharedPrefsHelper.getSetDndWakeLock(this, null)
        if (on && holder == DndWakeLock.NONE) {
            NotificationHelper.toggleDnd(this, DndWakeLock.POMODORO, true)
        } else if (!on && holder == DndWakeLock.POMODORO) {
            NotificationHelper.toggleDnd(this, DndWakeLock.POMODORO, false)
        }
    }

    // endregion

    // region Lock

    private fun rulesFor(snapshot: PomodoroSnapshot, position: Position): (String) -> LockReason? {
        val neverLock = device.neverLock()
        val settings = device.settingsApps()
        val filterActive = device.isShortsFilterActive
        val onPass = snapshot.passLeftMs > 0
        return { app ->
            PomodoroRules.evaluate(
                app, snapshot.session.config, position.segment.type,
                neverLock, settings, filterActive, onPass,
            )
        }
    }

    private fun lockReason(packageName: String): LockReason? {
        val snapshot = PomodoroStore.snapshot(this) ?: return null
        val position = snapshot.position ?: return null
        return rulesFor(snapshot, position)(packageName)
    }

    private fun enforce(snapshot: PomodoroSnapshot, position: Position) {
        val audio = getSystemService(AudioManager::class.java)
        // Never get in the way of an incoming call
        if (audio.mode == AudioManager.MODE_RINGTONE) return hideLock()

        val now = SystemClock.elapsedRealtime()
        val rules = rulesFor(snapshot, position)
        val screen = device.screenApps(appInForeground, lastHomeWallAt)
        val hit = decider.decide(screen, now, rules)
        if (hit != null) {
            lockedApp = hit.first
            lockedUntil = now + LOCK_SCREEN_MS
            sendHome(now)
        } else if (screen.pip.any { rules(it) != null } && audio.isMusicActive) {
            // A locked app must not keep playing in a floating window
            audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PAUSE))
            audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_MEDIA_PAUSE))
        }

        val app = lockedApp ?: return hideLock()
        val reason = rules(app)
        if (reason == null || now > lockedUntil || screen.primary?.let(device::isCallApp) == true) {
            return hideLock()
        }
        val content = LockContent(
            packageName = app,
            reason = reason,
            phase = position.segment.type,
            remainingMs = position.remainingMs,
            phaseDurationMs = position.segment.durationMs,
            focusRound = snapshot.session.config.focusNumber(position.segment),
            focusTotal = snapshot.session.config.focusRounds,
            passesLeft = PomodoroStore.emergencyPassesLeft(this),
        )
        main.post { if (!stopped && screenOn) overlay.show(content) }
    }

    private fun hideLock() {
        lockedApp = null
        main.post { overlay.hide() }
    }

    private fun sendHome(now: Long) {
        if (now - lastHomeAt < HOME_REPEAT_MS) return
        lastHomeAt = now
        lastHomeWallAt = System.currentTimeMillis()
        val pressed = MindfulAccessibilityService.instance
            ?.performGlobalAction(AccessibilityService.GLOBAL_ACTION_HOME) == true
        if (!pressed) {
            runCatching {
                startActivity(
                    Intent(Intent.ACTION_MAIN)
                        .addCategory(Intent.CATEGORY_HOME)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            }
        }
    }

    // endregion

    // region Alarms

    private fun alarmIntent(requestCode: Int): PendingIntent = PendingIntent.getBroadcast(
        this,
        requestCode,
        Intent(this, PomodoroReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun scheduleAlarms(snapshot: PomodoroSnapshot, position: Position) {
        val key = "${position.index}/${position.segment.endMs}/${snapshot.session.passUntil}"
        if (key == alarmKey) return
        alarmKey = key

        val alarms = getSystemService(AlarmManager::class.java)
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()
        val endAt = System.currentTimeMillis() + position.remainingMs + 250L
        if (exact) {
            // Alarm clocks are never deferred, even while the phone is dozing
            alarms.setAlarmClock(
                AlarmManager.AlarmClockInfo(endAt, openIntent()), alarmIntent(PHASE_ALARM)
            )
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, endAt, alarmIntent(PHASE_ALARM))
        }

        if (snapshot.passLeftMs > 0) {
            val passEnd = System.currentTimeMillis() + snapshot.passLeftMs + 250L
            if (exact) alarms.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, passEnd, alarmIntent(PASS_ALARM)
            ) else alarms.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, passEnd, alarmIntent(PASS_ALARM)
            )
        } else {
            alarms.cancel(alarmIntent(PASS_ALARM))
        }

        val warnIn = position.remainingMs - PomodoroConfig.MINUTE_MS
        if (position.segment.type == PhaseType.FOCUS || warnIn <= 0 ||
            position.segment.durationMs < 2 * PomodoroConfig.MINUTE_MS
        ) {
            alarms.cancel(alarmIntent(WARNING_ALARM))
        } else if (exact) {
            alarms.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, System.currentTimeMillis() + warnIn, alarmIntent(WARNING_ALARM)
            )
        } else {
            alarms.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, System.currentTimeMillis() + warnIn, alarmIntent(WARNING_ALARM)
            )
        }
    }

    private fun cancelAlarms() {
        val alarms = getSystemService(AlarmManager::class.java)
        alarms.cancel(alarmIntent(PHASE_ALARM))
        alarms.cancel(alarmIntent(WARNING_ALARM))
        alarms.cancel(alarmIntent(PASS_ALARM))
        alarmKey = ""
    }

    // endregion

    // region Notifications

    private fun createChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannels(
            listOf(
                NotificationChannel(
                    CHANNEL_TIMER,
                    appString(R.string.pomodoro_channel_timer),
                    NotificationManager.IMPORTANCE_LOW,
                ).apply { description = appString(R.string.pomodoro_channel_timer_info) },
                NotificationChannel(
                    CHANNEL_ALERTS,
                    appString(R.string.pomodoro_channel_alerts),
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = appString(R.string.pomodoro_channel_alerts_info)
                    enableVibration(true)
                    vibrationPattern = longArrayOf(0, 300, 150, 300)
                },
            )
        )
    }

    private fun openIntent(): PendingIntent = PendingIntent.getActivity(
        this,
        PHASE_ALARM,
        Intent(this, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .setData("com.mindfulfa.android://open/pomodoro".toUri())
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun phaseName(type: PhaseType) = when (type) {
        PhaseType.FOCUS -> R.string.pomodoro_phase_focus
        PhaseType.SHORT_BREAK -> R.string.pomodoro_phase_short_break
        PhaseType.LONG_BREAK -> R.string.pomodoro_phase_long_break
    }

    private fun timerNotification(snapshot: PomodoroSnapshot?): Notification {
        val builder = NotificationCompat.Builder(this, CHANNEL_TIMER)
            .setSmallIcon(R.drawable.ic_mindful_notification)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(openIntent())
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)

        val position = snapshot?.position
        if (position == null) {
            return builder.setContentTitle(appString(R.string.pomodoro_badge)).build()
        }
        val config = snapshot.session.config
        val persian = AppLanguage.isPersian(this)
        val text = when {
            !device.isShortsFilterActive -> appString(R.string.pomodoro_filter_off)
            snapshot.passLeftMs > 0 -> appString(
                R.string.pomodoro_notification_pass,
                PomodoroText.clock(snapshot.passLeftMs, persian),
            )

            else -> appString(
                R.string.pomodoro_notification_text,
                PomodoroText.clock(position.remainingMs, persian),
                PomodoroText.number(config.focusNumber(position.segment), persian),
                PomodoroText.number(config.focusRounds, persian),
            )
        }
        val done = position.segment.durationMs - position.remainingMs
        return builder
            .setContentTitle(
                appString(
                    R.string.pomodoro_notification_title,
                    appString(phaseName(position.segment.type))
                )
            )
            .setContentText(text)
            .setProgress(1000, (done * 1000 / position.segment.durationMs).toInt(), false)
            .build()
    }

    private fun updateNotification(snapshot: PomodoroSnapshot) {
        val position = snapshot.position ?: return
        val key = "${position.index}/${(position.remainingMs + 999) / 1000}/" +
                "${(snapshot.passLeftMs + 999) / 1000}/${device.isShortsFilterActive}"
        if (key == notificationKey) return
        notificationKey = key
        getSystemService(NotificationManager::class.java)
            .notify(TIMER_ID, timerNotification(snapshot))
    }

    private fun alert(id: Int, title: String, text: String) {
        val notification = NotificationCompat.Builder(this, CHANNEL_ALERTS)
            .setSmallIcon(R.drawable.ic_mindful_notification)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(openIntent())
            .build()
        val manager = getSystemService(NotificationManager::class.java)
        manager.cancel(id)
        manager.notify(id, notification)
        Utils.vibrateDevice(this, 400L)
    }

    // endregion
}
