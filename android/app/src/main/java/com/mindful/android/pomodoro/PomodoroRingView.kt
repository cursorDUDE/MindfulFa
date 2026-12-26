/*
 * MindfulFa strict Pomodoro. Added to the Persian edition by Parsa (@Im_troller).
 *
 * This source code is licensed under the GPL-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */
package com.mindful.android.pomodoro

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.util.AttributeSet
import android.view.View
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

/** Countdown ring used by the lock overlay. */
class PomodoroRingView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
) : View(context, attrs) {
    private var time = ""
    private var caption = ""
    private var fraction = 1f

    private val density = resources.displayMetrics.density
    private val track = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 12f * density
        color = 0x33FFFFFF
    }
    private val arc = Paint(track).apply {
        color = Color.WHITE
        strokeCap = Paint.Cap.ROUND
    }
    private val knob = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
    private val glow = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0x40FFFFFF }
    private val timePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textAlign = Paint.Align.CENTER
        textSize = 46f * density
        typeface = Typeface.DEFAULT_BOLD
    }
    private val captionPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = 0xCCFFFFFF.toInt()
        textAlign = Paint.Align.CENTER
        textSize = 15f * density
    }
    private val bounds = RectF()

    fun setFonts(bold: Typeface, regular: Typeface) {
        timePaint.typeface = bold
        captionPaint.typeface = regular
        invalidate()
    }

    fun set(time: String, caption: String, fraction: Float) {
        this.time = time
        this.caption = caption
        this.fraction = fraction.coerceIn(0f, 1f)
        contentDescription = "$time $caption"
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val size = min(width, height).toFloat()
        val inset = track.strokeWidth * 1.5f
        val radius = size / 2f - inset
        val cx = width / 2f
        val cy = height / 2f
        bounds.set(cx - radius, cy - radius, cx + radius, cy + radius)
        canvas.drawArc(bounds, 0f, 360f, false, track)
        val sweep = 360f * fraction
        canvas.drawArc(bounds, -90f, sweep, false, arc)

        val angle = Math.toRadians((sweep - 90f).toDouble())
        val x = cx + radius * cos(angle).toFloat()
        val y = cy + radius * sin(angle).toFloat()
        canvas.drawCircle(x, y, track.strokeWidth * 1.2f, glow)
        canvas.drawCircle(x, y, track.strokeWidth * 0.65f, knob)

        canvas.drawText(time, cx, cy + timePaint.textSize * 0.2f, timePaint)
        canvas.drawText(caption, cx, cy + timePaint.textSize * 0.2f + captionPaint.textSize * 2f, captionPaint)
    }
}
