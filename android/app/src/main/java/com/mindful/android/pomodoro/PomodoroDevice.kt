/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.SystemClock
import android.provider.Settings
import android.telecom.TelecomManager
import android.view.inputmethod.InputMethodManager
import com.mindful.android.services.accessibility.MindfulAccessibilityService

/** Device specific package lists and foreground app detection. */
class PomodoroDevice(private val context: Context) {
    companion object {
        private const val SYSTEM_UI = "com.android.systemui"

        private val CALL_APPS = setOf(
            "com.android.phone",
            "com.android.server.telecom",
            "com.android.dialer",
            "com.google.android.dialer",
            "com.samsung.android.dialer",
            "com.android.incallui",
            "com.samsung.android.incallui",
            "com.android.emergency",
            "com.google.android.apps.safetyhub",
        )

        private val ALWAYS_ALLOWED = CALL_APPS + setOf(
            "android",
            SYSTEM_UI,
            "com.android.permissioncontroller",
            "com.google.android.permissioncontroller",
        )

        private val INSTALLERS = setOf(
            "com.android.settings",
            "com.android.packageinstaller",
            "com.google.android.packageinstaller",
            "com.samsung.android.packageinstaller",
            "com.miui.packageinstaller",
            "com.miui.securitycenter",
        )
    }

    private var neverLockCache: Set<String> = emptySet()
    private var settingsCache: Set<String> = emptySet()
    private var callAppsCache: Set<String> = emptySet()
    private var cachedAt = 0L

    // Usage stats fallback
    private var lastQueryAt = 0L
    private var lastResumed: String? = null
    private var lastResumedAt = 0L

    val isShortsFilterActive: Boolean get() = MindfulAccessibilityService.instance != null

    @Synchronized
    private fun refreshIfStale() {
        val now = SystemClock.elapsedRealtime()
        if (cachedAt != 0L && now - cachedAt < 30_000L) return
        cachedAt = now
        val pm = context.packageManager

        fun resolve(intent: Intent): String? =
            pm.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)?.activityInfo?.packageName

        val settings = resolve(Intent(Settings.ACTION_SETTINGS))
        settingsCache = INSTALLERS + listOfNotNull(settings).filter { it != "android" }

        callAppsCache = buildSet {
            addAll(CALL_APPS)
            resolve(Intent(Intent.ACTION_DIAL))?.takeIf { it != "android" }?.let(::add)
            runCatching {
                (context.getSystemService(Context.TELECOM_SERVICE) as TelecomManager).defaultDialerPackage
            }.getOrNull()?.let(::add)
        }

        neverLockCache = buildSet {
            addAll(ALWAYS_ALLOWED)
            addAll(callAppsCache)
            add(context.packageName)
            resolve(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME))
                ?.takeIf { it !in settingsCache }?.let(::add)
            runCatching {
                (context.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager)
                    .enabledInputMethodList.forEach { add(it.packageName) }
            }
        }
    }

    fun neverLock(): Set<String> {
        refreshIfStale()
        return neverLockCache
    }

    fun settingsApps(): Set<String> {
        refreshIfStale()
        return settingsCache
    }

    /**
     * Apps on screen. [appInForeground] tells whether MindfulFa's own screen is showing.
     * Without window information (accessibility off, or everything covered by our
     * lock) the last resumed activity is used, unless it is older than [notBeforeWallMs].
     */
    fun screenApps(appInForeground: Boolean, notBeforeWallMs: Long = 0L): ScreenApps {
        fun relevant(app: String) =
            app != SYSTEM_UI && (appInForeground || app != context.packageName)

        val resumed = resumedFromUsageStats()
        val windows = MindfulAccessibilityService.instance?.screenApps()
        if (windows != null) {
            val primary = windows.primary?.takeIf(::relevant)
            val others = windows.others.filter(::relevant)
            if (primary != null || others.isNotEmpty() || windows.pip.isNotEmpty()) {
                return ScreenApps(primary, others, windows.pip)
            }
        }
        return ScreenApps(resumed?.takeIf { lastResumedAt >= notBeforeWallMs && relevant(it) })
    }

    /** Apps that may show a call screen. The lock never covers them. */
    fun isCallApp(app: String): Boolean {
        refreshIfStale()
        return app in callAppsCache
    }

    private fun resumedFromUsageStats(): String? {
        return runCatching {
            val manager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val now = System.currentTimeMillis()
            val from = if (lastQueryAt == 0L) now - 60 * 60 * 1000L else lastQueryAt - 2_000L
            lastQueryAt = now
            val events = manager.queryEvents(from, now)
            val event = UsageEvents.Event()
            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                @Suppress("DEPRECATION")
                if (event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                    lastResumed = event.packageName
                    lastResumedAt = event.timeStamp
                }
            }
            lastResumed
        }.getOrNull()
    }
}
