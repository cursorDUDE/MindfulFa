/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Wakes the Pomodoro service exactly when a phase is about to change. */
class PomodoroReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        PomodoroService.ensureRunning(context)
    }
}
