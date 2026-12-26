package com.mindful.android.utils

import android.content.Context

/** No network requests. At most one invitation in a rolling two-week window. */
object ChannelInvite {
    const val INTERVAL = 14L * 24 * 60 * 60 * 1000
    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences("mindful_ui", Context.MODE_PRIVATE)

    @Synchronized
    fun claim(context: Context, now: Long = System.currentTimeMillis()): Boolean {
        val prefs = prefs(context)
        if (prefs.getBoolean("updates_hidden", false)) return false
        val last = prefs.getLong("updates_shown", 0L)
        if (last != 0L && now - last < INTERVAL) return false
        prefs.edit().putLong("updates_shown", now).apply()
        return true
    }

    fun hide(context: Context) {
        prefs(context).edit().putBoolean("updates_hidden", true).apply()
    }
}
