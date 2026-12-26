/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.Button
import android.widget.ImageView
import android.widget.TextView
import androidx.annotation.MainThread
import androidx.core.net.toUri
import com.mindful.android.MainActivity
import com.mindful.android.R
import com.mindful.android.helpers.storage.SharedPrefsHelper
import com.mindful.android.utils.AppLanguage

data class LockContent(
    val packageName: String,
    val reason: LockReason,
    val phase: PhaseType,
    val remainingMs: Long,
    val phaseDurationMs: Long,
    val focusRound: Int,
    val focusTotal: Int,
    /** Emergency passes left today, offered for locked apps. */
    val passesLeft: Int = 0,
)

/** Full screen lock shown above a locked app. Must be used on the main thread. */
class PomodoroOverlay(
    private val baseContext: Context,
    /** The user closed the lock screen with its button. */
    private val onDismiss: () -> Unit,
) {
    private val windowManager =
        baseContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private var view: View? = null
    private var shownFor: Pair<String, LockReason>? = null

    val isShowing: Boolean get() = view != null

    @MainThread
    fun show(content: LockContent) {
        if (!Settings.canDrawOverlays(baseContext)) return
        val key = content.packageName to content.reason
        if (view != null && shownFor != key) hide()
        if (view == null) {
            runCatching {
                val built = build(content)
                windowManager.addView(built, layoutParams())
                view = built
                shownFor = key
                built.alpha = 0f
                built.animate().alpha(1f).setDuration(220).start()
            }.onFailure {
                Log.e("Mindful.PomodoroOverlay", "Unable to show the lock", it)
                SharedPrefsHelper.insertCrashLogToPrefs(baseContext, it)
            }
        }
        view?.let { bind(it, content) }
    }

    @MainThread
    fun hide() {
        val current = view ?: return
        view = null
        shownFor = null
        runCatching { windowManager.removeViewImmediate(current) }
    }

    private fun build(content: LockContent): View {
        val context = AppLanguage.localized(baseContext)
        val inflater = LayoutInflater.from(baseContext).cloneInContext(context)
        val root = inflater.inflate(R.layout.overlay_pomodoro_lock, null)
        root.layoutDirection = context.resources.configuration.layoutDirection
        if (AppLanguage.isPersian(baseContext)) applyPersianFont(root)

        val colors = when (content.reason) {
            LockReason.FOCUS -> intArrayOf(0xFF2B1055.toInt(), 0xFF7A1E5C.toInt(), 0xFFD1495B.toInt())
            LockReason.BREAK -> intArrayOf(0xFF0B1F33.toInt(), 0xFF155263.toInt(), 0xFF2A9D8F.toInt())
            else -> intArrayOf(0xFF10131F.toInt(), 0xFF1F2544.toInt(), 0xFF45407A.toInt())
        }
        root.findViewById<View>(R.id.pomodoro_lock_root).background =
            GradientDrawable(GradientDrawable.Orientation.TL_BR, colors)

        val pm = baseContext.packageManager
        runCatching {
            val info = pm.getApplicationInfo(content.packageName, 0)
            root.findViewById<ImageView>(R.id.pomodoro_lock_app_icon)
                .setImageDrawable(pm.getApplicationIcon(info))
        }

        root.findViewById<Button>(R.id.pomodoro_lock_home).setOnClickListener {
            val home = Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_HOME)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            runCatching { baseContext.startActivity(home) }
            hide()
            onDismiss()
        }
        // Like the app blocker, the pass is confirmed inside the app
        root.findViewById<Button>(R.id.pomodoro_lock_emergency).setOnClickListener {
            val open = Intent(baseContext, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .setData("com.mindfulfa.android://open/pomodoro".toUri())
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            runCatching { baseContext.startActivity(open) }
            hide()
            onDismiss()
        }
        return root
    }

    private fun bind(root: View, content: LockContent) {
        val context = AppLanguage.localized(baseContext)
        val persian = AppLanguage.isPersian(baseContext)
        val pm = baseContext.packageManager
        val appName = runCatching {
            pm.getApplicationLabel(pm.getApplicationInfo(content.packageName, 0)).toString()
        }.getOrDefault(content.packageName)

        val (title, subtitle) = when (content.reason) {
            LockReason.FOCUS -> R.string.pomodoro_lock_focus_title to R.string.pomodoro_lock_focus_info
            LockReason.BREAK -> R.string.pomodoro_lock_break_title to R.string.pomodoro_lock_break_info
            LockReason.SHORT_VIDEO ->
                R.string.pomodoro_lock_short_title to R.string.pomodoro_lock_short_info
            LockReason.UNFILTERED_SHORTS ->
                R.string.pomodoro_lock_unfiltered_title to R.string.pomodoro_lock_unfiltered_info
            LockReason.SETTINGS ->
                R.string.pomodoro_lock_settings_title to R.string.pomodoro_lock_settings_info
        }
        root.findViewById<TextView>(R.id.pomodoro_lock_title).text = context.getString(title)
        root.findViewById<TextView>(R.id.pomodoro_lock_info).text =
            context.getString(subtitle, "\u2068$appName\u2069")

        val caption = if (content.phase == PhaseType.FOCUS) R.string.pomodoro_until_break
        else R.string.pomodoro_until_focus
        root.findViewById<PomodoroRingView>(R.id.pomodoro_lock_ring).set(
            time = PomodoroText.clock(content.remainingMs, persian),
            caption = context.getString(caption),
            fraction = content.remainingMs.toFloat() / content.phaseDurationMs.coerceAtLeast(1L),
        )
        root.findViewById<TextView>(R.id.pomodoro_lock_progress).text = context.getString(
            R.string.pomodoro_round_of,
            PomodoroText.number(content.focusRound, persian),
            PomodoroText.number(content.focusTotal, persian),
        )
        root.findViewById<Button>(R.id.pomodoro_lock_emergency).apply {
            val offered = content.passesLeft > 0 &&
                    (content.reason == LockReason.FOCUS || content.reason == LockReason.BREAK)
            visibility = if (offered) View.VISIBLE else View.GONE
            text = context.getString(
                R.string.pomodoro_lock_emergency,
                PomodoroText.number(content.passesLeft, persian),
            )
        }
    }

    private fun applyPersianFont(view: View) {
        if (view is PomodoroRingView) {
            view.setFonts(face("Bold"), face("Regular"))
        } else if (view is ViewGroup) {
            for (i in 0 until view.childCount) applyPersianFont(view.getChildAt(i))
        } else if (view is TextView) {
            val bold = view.typeface?.isBold == true || view is Button
            view.typeface = face(if (bold) "SemiBold" else "Regular")
        }
    }

    private val faces = HashMap<String, Typeface>()

    private fun face(weight: String): Typeface = faces.getOrPut(weight) {
        runCatching {
            Typeface.createFromAsset(
                baseContext.assets,
                "flutter_assets/assets/fonts/Vazirmatn-$weight.ttf"
            )
        }.getOrDefault(Typeface.DEFAULT)
    }

    private fun layoutParams() = WindowManager.LayoutParams(
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManager.LayoutParams.MATCH_PARENT,
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        },
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
        PixelFormat.TRANSLUCENT,
    ).apply {
        gravity = Gravity.TOP or Gravity.START
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
    }
}
