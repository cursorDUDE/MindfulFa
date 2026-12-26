/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

/** Digits and clock formatting, kept in one left-to-right run. */
object PomodoroText {
    fun digits(value: String, persian: Boolean): String =
        if (!persian) value
        else value.map { if (it in '0'..'9') ('۰' + (it - '0')) else it }.joinToString("")

    fun number(value: Int, persian: Boolean): String = digits(value.toString(), persian)

    /** MM:SS, or H:MM:SS for long blocks. Rounds up so a fresh phase shows its full length. */
    fun clock(millis: Long, persian: Boolean): String {
        val total = (millis.coerceAtLeast(0L) + 999L) / 1000L
        val hours = total / 3600
        val minutes = total / 60 % 60
        val seconds = total % 60
        fun two(n: Long) = n.toString().padStart(2, '0')
        val value = if (hours > 0) "$hours:${two(minutes)}:${two(seconds)}"
        else "${two(minutes)}:${two(seconds)}"
        return "\u2066" + digits(value, persian) + "\u2069"
    }
}
