package app.healthtracker.health_tracker.widgets

import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.text.Layout as TextLayout
import android.text.StaticLayout
import android.text.TextPaint
import android.text.TextUtils
import kotlin.math.max
import kotlin.math.min

// A small flex layout drawn on a canvas. Android widgets can't use the app's fonts or draw charts on their own, so each
// one is a picture with invisible buttons on top (see WidgetUpdater). All sizes are dp.

/** A place that can be tapped: [action] is `open/…`, `save/…` or `do/…`, see WidgetActionReceiver. */
class Zone(val rect: RectF, val action: String, val label: String)

class Fonts(val light: Typeface, val regular: Typeface, val medium: Typeface)

class Painter(val canvas: Canvas, val fonts: Fonts) {
    val zones = mutableListOf<Zone>()
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG)

    /** Texts that were cut or parts that did not fit; read by the debug gallery. */
    val issues = mutableListOf<String>()

    fun round(x: Float, y: Float, w: Float, h: Float, r: Float, color: Int) {
        fill.style = Paint.Style.FILL
        fill.color = color
        canvas.drawRoundRect(x, y, x + w, y + h, r, r, fill)
    }

    fun outline(x: Float, y: Float, w: Float, h: Float, r: Float, color: Int, width: Float = 1f) {
        fill.style = Paint.Style.STROKE
        fill.strokeWidth = width
        fill.color = color
        val i = width / 2
        canvas.drawRoundRect(x + i, y + i, x + w - i, y + h - i, r, r, fill)
    }
}

enum class Align { START, CENTER, END, STRETCH, BASELINE }
enum class Justify { START, CENTER, BETWEEN, EVENLY }

class Size(val w: Float, val h: Float)

abstract class Node {
    var width = -1f
    var height = -1f
    var maxHeight = Float.MAX_VALUE
    var grow = 0f

    /** May get narrower than its content when there is not enough room. */
    var shrink = false
    var padX = 0f
    var padY = 0f
    var bg = 0
    var stroke = 0
    var radius = 0f
    var action: String? = null
    var label = ""
    var alpha = 1f

    protected abstract fun measure(maxW: Float): Size
    protected abstract fun draw(p: Painter, x: Float, y: Float, w: Float, h: Float)

    /** Distance from the top to the line the text stands on. */
    open fun baseline(maxW: Float): Float = size(maxW).h

    fun size(maxW: Float): Size {
        val outer = if (width >= 0) width else maxW
        val s = measure(max(0f, outer - 2 * padX))
        return Size(
            if (width >= 0) width else s.w + 2 * padX,
            min(maxHeight, if (height >= 0) height else s.h + 2 * padY),
        )
    }

    fun paint(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        val layer = if (alpha < 1f) p.canvas.saveLayerAlpha(x, y, x + w, y + h, (alpha * 255).toInt()) else -1
        if (bg != 0) p.round(x, y, w, h, radius, bg)
        if (stroke != 0) p.outline(x, y, w, h, radius, stroke)
        draw(p, x + padX, y + padY, w - 2 * padX, h - 2 * padY)
        if (layer >= 0) p.canvas.restoreToCount(layer)
        action?.let { a ->
            val m = p.canvas.matrixRect(x, y, w, h)
            p.zones += Zone(m, a, label)
        }
    }

    /** Zones are kept in the coordinates of the whole widget; only translate and scale are used. */
    @Suppress("DEPRECATION")
    private fun Canvas.matrixRect(x: Float, y: Float, w: Float, h: Float): RectF =
        RectF(x, y, x + w, y + h).also { matrix.mapRect(it) }
}

class Text(
    val text: String,
    val size: Float,
    val color: Int,
    private val weight: Int = 400,
    private val lines: Int = 1,
    private val align: Align = Align.START,
    private val lineHeight: Float = 1.25f,
    private val spacing: Float = 0f,
) : Node() {
    private fun paint(f: Fonts) = TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).apply {
        typeface = when (weight) {
            300 -> f.light
            500 -> f.medium
            else -> f.regular
        }
        textSize = this@Text.size
        color = this@Text.color
        letterSpacing = spacing
    }

    private val tp by lazy { paint(Current.fonts) }

    private fun block(w: Float) = StaticLayout.Builder.obtain(text, 0, text.length, tp, max(1, w.toInt()))
        .setMaxLines(lines)
        .setEllipsize(TextUtils.TruncateAt.END)
        .setIncludePad(false)
        .setAlignment(if (align == Align.CENTER) TextLayout.Alignment.ALIGN_CENTER else TextLayout.Alignment.ALIGN_NORMAL)
        .build()

    override fun measure(maxW: Float): Size {
        val one = tp.measureText(text)
        if (lines > 1 && one > maxW) return Size(maxW, block(maxW).height.toFloat())
        return Size(one, size * lineHeight)
    }

    override fun baseline(maxW: Float): Float {
        val m = tp.fontMetrics
        return (size * lineHeight - (m.descent - m.ascent)) / 2 - m.ascent
    }

    override fun draw(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        val one = tp.measureText(text)
        if (lines > 1 && one > w) {
            val b = block(w)
            if (b.lineCount > 0 && b.getEllipsisCount(b.lineCount - 1) > 0) p.issues += "cut: $text"
            p.canvas.save()
            p.canvas.translate(x, y + (h - b.height) / 2)
            b.draw(p.canvas)
            p.canvas.restore()
            return
        }
        var t: CharSequence = text
        var tw = one
        // A bit too long, mostly in another language: smaller letters, before anything is cut.
        tp.textSize = size
        if (one > w + 0.5f) {
            tp.textSize = size * max(0.78f, 0.99f * w / one)
            tw = tp.measureText(text)
            if (tw > w + 0.5f) {
                p.issues += (if (shrink) "short: " else "CUT: ") + text
                t = TextUtils.ellipsize(text, tp, w, TextUtils.TruncateAt.END)
                tw = tp.measureText(t, 0, t.length)
            }
        }
        val line = baseline(w)
        val left = when (align) {
            Align.CENTER -> x + (w - tw) / 2
            Align.END -> x + w - tw
            else -> x
        }
        p.canvas.drawText(t, 0, t.length, left, y + (h - size * lineHeight) / 2 + line, tp)
        tp.textSize = size
    }
}

class Flex(
    private val row: Boolean,
    private val gap: Float,
    private val align: Align,
    private val justify: Justify,
    private val kids: List<Node>,
) : Node() {
    private fun gaps() = gap * max(0, kids.size - 1)

    /** Widths of the children in a row. */
    private fun widths(w: Float): FloatArray {
        val room = w - gaps()
        val out = FloatArray(kids.size) { if (kids[it].grow > 0) 0f else kids[it].size(Float.MAX_VALUE / 4).w }
        var over = out.sum() - room
        if (over > 0) {
            // The widest one that may shrink gives way first.
            while (over > 0.5f) {
                val soft = kids.indices.filter { kids[it].shrink && out[it] > 1f }
                if (soft.isEmpty()) break
                val top = soft.maxOf { out[it] }
                val widest = soft.filter { out[it] > top - 0.5f }
                val next = soft.filter { out[it] <= top - 0.5f }.maxOfOrNull { out[it] } ?: 0f
                val cut = min(over / widest.size, top - next)
                widest.forEach { out[it] -= cut }
                over -= cut * widest.size
            }
        } else {
            val total = kids.sumOf { it.grow.toDouble() }.toFloat()
            if (total > 0) kids.indices.filter { kids[it].grow > 0 }.forEach { out[it] = -over * kids[it].grow / total }
        }
        return out
    }

    override fun measure(maxW: Float): Size {
        if (kids.isEmpty()) return Size(0f, 0f)
        if (!row) {
            val s = kids.map { it.size(maxW) }
            return Size(s.maxOf { it.w }, s.sumOf { it.h.toDouble() }.toFloat() + gaps())
        }
        val natural = kids.sumOf { it.size(Float.MAX_VALUE / 4).w.toDouble() }.toFloat() + gaps()
        val ws = widths(if (kids.any { it.grow > 0 }) maxW else min(maxW, natural))
        val hs = kids.indices.map { kids[it].size(ws[it]).h }
        val h = if (align == Align.BASELINE) {
            val b = kids.indices.map { kids[it].baseline(ws[it]) }
            b.max() + kids.indices.maxOf { hs[it] - b[it] }
        } else {
            hs.max()
        }
        return Size(if (kids.any { it.grow > 0 }) min(maxW, natural) else natural, h)
    }

    override fun baseline(maxW: Float): Float {
        if (kids.isEmpty()) return 0f
        return if (row) kids.maxOf { it.baseline(maxW) } else kids.first().baseline(maxW)
    }

    override fun draw(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        if (kids.isEmpty()) return
        if (row) drawRow(p, x, y, w, h) else drawColumn(p, x, y, w, h)
    }

    private fun spread(free: Float): Pair<Float, Float> {
        val room = max(0f, free)
        return when (justify) {
            Justify.START -> 0f to gap
            Justify.CENTER -> room / 2 to gap
            Justify.BETWEEN -> if (kids.size > 1) 0f to gap + room / (kids.size - 1) else 0f to gap
            Justify.EVENLY -> room / (kids.size + 1) to gap + room / (kids.size + 1)
        }
    }

    private fun drawRow(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        val ws = widths(w)
        val free = w - gaps() - ws.sum()
        if (free < -1f) p.issues += "WIDE by ${-free}"
        val (start, step) = spread(if (kids.any { it.grow > 0 }) 0f else free)
        val base = if (align == Align.BASELINE) kids.indices.maxOf { kids[it].baseline(ws[it]) } else 0f
        var at = x + start
        for (i in kids.indices) {
            val k = kids[i]
            val kh = if (align == Align.STRETCH && k.height < 0) min(h, k.maxHeight) else k.size(ws[i]).h
            val ky = when (align) {
                Align.CENTER -> y + (h - kh) / 2
                Align.END -> y + h - kh
                Align.BASELINE -> y + base - k.baseline(ws[i])
                else -> y
            }
            k.paint(p, at, ky, ws[i], kh)
            at += ws[i] + step
        }
    }

    private fun drawColumn(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        val hs = FloatArray(kids.size) { if (kids[it].grow > 0) 0f else kids[it].size(w).h }
        val free = h - gaps() - hs.sum()
        if (free < -1f) p.issues += "HIGH by ${-free}"
        val total = kids.sumOf { it.grow.toDouble() }.toFloat()
        if (total > 0 && free > 0) {
            kids.indices.filter { kids[it].grow > 0 }.forEach { hs[it] = min(kids[it].maxHeight, free * kids[it].grow / total) }
        }
        val (start, step) = spread(h - gaps() - hs.sum())
        var at = y + start
        for (i in kids.indices) {
            val k = kids[i]
            val kw = if (align == Align.STRETCH && k.width < 0) w else min(w, k.size(w).w)
            val kx = when (align) {
                Align.CENTER -> x + (w - kw) / 2
                Align.END -> x + w - kw
                else -> x
            }
            k.paint(p, kx, at, kw, hs[i])
            at += hs[i] + step
        }
    }
}

/** As many of [rows] as fit, each [rowHeight] high. */
class Rows(private val rows: List<Node>, private val rowHeight: Float, private val most: Int = Int.MAX_VALUE) : Node() {
    override fun measure(maxW: Float) = Size(maxW, min(rows.size, most) * rowHeight)

    override fun draw(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        val n = min(min(rows.size, most), ((h + 0.5f) / rowHeight).toInt())
        for (i in 0 until n) rows[i].paint(p, x, y + i * rowHeight, w, rowHeight)
    }
}

/** Free drawing in the given box. */
class Draw(private val w: Float, private val h: Float, private val f: (Painter, RectF) -> Unit) : Node() {
    override fun measure(maxW: Float) = Size(min(w, maxW), h)
    override fun draw(p: Painter, x: Float, y: Float, w: Float, h: Float) = f(p, RectF(x, y, x + w, y + h))
}

fun row(vararg kids: Node?, gap: Float = 8f, align: Align = Align.CENTER, justify: Justify = Justify.START) =
    Flex(true, gap, align, justify, kids.filterNotNull())

fun between(vararg kids: Node?, gap: Float = 8f, align: Align = Align.CENTER) =
    row(*kids, gap = gap, align = align, justify = Justify.BETWEEN)

fun col(vararg kids: Node?, gap: Float = 0f, align: Align = Align.STRETCH, justify: Justify = Justify.START) =
    Flex(false, gap, align, justify, kids.filterNotNull())

fun space() = Draw(0f, 0f) { _, _ -> }.grow()

fun <T : Node> T.grow(f: Float = 1f) = apply { grow = f }
fun <T : Node> T.soft() = apply { shrink = true }
fun <T : Node> T.w(v: Float) = apply { width = v }
fun <T : Node> T.h(v: Float) = apply { height = v }
fun <T : Node> T.maxH(v: Float) = apply { maxHeight = v }
fun <T : Node> T.pad(x: Float, y: Float = 0f) = apply { padX = x; padY = y }
fun <T : Node> T.fill(color: Int, r: Float) = apply { bg = color; radius = r }
fun <T : Node> T.line(color: Int, r: Float) = apply { stroke = color; radius = r }
fun <T : Node> T.tap(a: String, text: String) = apply { action = a; label = text }

/** Fonts for measuring; loaded once per process. */
object Current {
    lateinit var fonts: Fonts
}

/** Path data with absolute M, L, C and Z, plus O (circle: x y r) and R (round rect: x y w h r). */
fun parsePath(d: String): Path {
    val path = Path()
    val t = Regex("[A-Z]|-?[0-9]*\\.?[0-9]+").findAll(d).map { it.value }.toList()
    var i = 0
    var cmd = 'M'
    fun n() = t[i++].toFloat()
    while (i < t.size) {
        if (t[i][0].isLetter()) cmd = t[i++][0]
        when (cmd) {
            'M' -> { path.moveTo(n(), n()); cmd = 'L' }
            'L' -> path.lineTo(n(), n())
            'C' -> path.cubicTo(n(), n(), n(), n(), n(), n())
            'O' -> path.addCircle(n(), n(), n(), Path.Direction.CW)
            'R' -> { val x = n(); val y = n(); val w = n(); val h = n(); val r = n(); path.addRoundRect(x, y, x + w, y + h, r, r, Path.Direction.CW) }
            'Z' -> path.close()
        }
    }
    return path
}
