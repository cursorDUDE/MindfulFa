package com.mindful.android.utils

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

/** Services use their own contexts, often created long after the Activity has gone. */
object AppLanguage {
    private const val KEY = "language"
    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences("mindful_ui", Context.MODE_PRIVATE)

    fun set(context: Context, code: String) {
        prefs(context).edit().putString(KEY, code.replace('_', '-').ifBlank { "fa" }).apply()
    }

    private fun locale(context: Context) =
        Locale.forLanguageTag(prefs(context).getString(KEY, "fa") ?: "fa")

    fun isPersian(context: Context) = locale(context).language == "fa"

    fun localized(context: Context): Context {
        val locale = locale(context)
        val current = context.resources.configuration
        if (current.locales[0] == locale) return context
        val config = Configuration(current).apply {
            setLocale(locale)
            setLayoutDirection(locale)
        }
        return context.createConfigurationContext(config)
    }
}

fun Context.appString(id: Int, vararg args: Any?): String {
    val ui = AppLanguage.localized(this)
    return if (args.isEmpty()) ui.getString(id) else ui.getString(id, *args)
}
