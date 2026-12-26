/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.content.Context
import com.mindful.android.helpers.device.PermissionsHelper
import com.mindful.android.services.accessibility.MindfulAccessibilityService
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/** Method channel calls of the Pomodoro screen. */
object PomodoroBridge {
    val METHODS = setOf(
        "pomodoroStatus",
        "pomodoroSaveConfig",
        "pomodoroSetEnabled",
        "pomodoroStart",
        "pomodoroSkipBreak",
        "pomodoroEndFlexible",
        "pomodoroRequestExit",
        "pomodoroCancelExit",
        "pomodoroConfirmExit",
        "pomodoroUseEmergency",
        "pomodoroEndEmergency",
        "pomodoroClearResult",
    )

    fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pomodoroStatus" -> result.success(status(context).toString())

            "pomodoroSaveConfig" -> {
                PomodoroStore.saveConfig(context, parse(call))
                result.success(true)
            }

            "pomodoroSetEnabled" -> {
                val done = PomodoroStore.setEnabled(context, call.arguments<Boolean>() ?: true)
                sync(context)
                result.success(done)
            }

            "pomodoroStart" -> {
                val error = start(context, parse(call))
                sync(context)
                result.success(error ?: "ok")
            }

            "pomodoroSkipBreak" -> {
                val done = PomodoroStore.skipBreak(context)
                sync(context)
                result.success(done)
            }

            "pomodoroEndFlexible" -> {
                val done = PomodoroStore.endFlexible(context)
                sync(context)
                result.success(done)
            }

            "pomodoroRequestExit" -> result.success(PomodoroStore.requestExit(context))

            "pomodoroCancelExit" -> {
                PomodoroStore.cancelExit(context)
                result.success(true)
            }

            "pomodoroConfirmExit" -> {
                val error = PomodoroStore.confirmExit(context, call.arguments<String>() ?: "")
                sync(context)
                result.success(error ?: "ok")
            }

            "pomodoroUseEmergency" -> {
                val error = PomodoroStore.useEmergencyPass(context)
                sync(context)
                result.success(error ?: "ok")
            }

            "pomodoroEndEmergency" -> {
                val done = PomodoroStore.endEmergencyPass(context)
                sync(context)
                result.success(done)
            }

            "pomodoroClearResult" -> {
                PomodoroStore.clearLastResult(context)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    private fun parse(call: MethodCall): PomodoroConfig = runCatching {
        PomodoroJson.config(JSONObject(call.arguments<String>() ?: "{}"))
    }.getOrDefault(PomodoroConfig())

    private fun start(context: Context, config: PomodoroConfig): String? {
        // Without these three the lock could be walked around
        val ready = PermissionsHelper.getAndAskAccessibilityPermission(context, false) &&
                PermissionsHelper.getAndAskDisplayOverlayPermission(context, false) &&
                PermissionsHelper.getAndAskUsageAccessPermission(context, false)
        if (!ready) return "permissions"
        return PomodoroStore.start(context, config)
    }

    private fun sync(context: Context) {
        MindfulAccessibilityService.instance?.refreshPomodoro()
        PomodoroService.ensureRunning(context)
    }

    private fun status(context: Context): JSONObject {
        // Restarts the service if the system stopped it
        PomodoroService.ensureRunning(context)

        val json = JSONObject()
            .put("enabled", PomodoroStore.isEnabled(context))
            .put("config", PomodoroJson.toJson(PomodoroStore.loadConfig(context)))
            .put("filterActive", MindfulAccessibilityService.instance != null)
            .put("emergencyPasses", PomodoroStore.emergencyPassesLeft(context))

        val stats = PomodoroStore.todayStats(context)
        json.put(
            "stats",
            JSONObject().put("rounds", stats.focusRounds).put("minutes", stats.focusMinutes)
        )
        PomodoroStore.lastResult(context)?.let { json.put("result", PomodoroJson.toJson(it)) }

        PomodoroStore.snapshot(context)?.let { snapshot ->
            val config = snapshot.session.config
            val position = snapshot.position
            if (position == null) {
                // The service records it within moments. Report it now, otherwise the screen
                // stops polling before the result exists and never shows it.
                val done = PomodoroTimeline(config).completedFocus(snapshot.timelineMs)
                json.put(
                    "result",
                    PomodoroJson.toJson(
                        PomodoroResult(true, done, config.focusRounds, System.currentTimeMillis())
                    ),
                )
                return@let
            }
            val segments = JSONArray()
            config.segments().forEach {
                segments.put(
                    JSONObject().put("type", it.type.name).put("durationMs", it.durationMs)
                )
            }
            val session = JSONObject()
                .put("config", PomodoroJson.toJson(config))
                .put("phase", position.segment.type.name)
                .put("index", position.index)
                .put("remainingMs", position.remainingMs)
                .put("durationMs", position.segment.durationMs)
                .put("segments", segments)
                .put("focusNumber", config.focusNumber(position.segment))
                .put("focusTotal", config.focusRounds)
                .put("focusDone", PomodoroTimeline(config).completedFocus(snapshot.timelineMs))
                .put("strictness", config.strictness.name)
            PomodoroStore.exitCoolDownLeft(snapshot)?.let { session.put("exitCoolDownMs", it) }
            if (snapshot.passLeftMs > 0) session.put("emergencyLeftMs", snapshot.passLeftMs)
            json.put("session", session)
        }
        return json
    }
}
