package app.healthtracker.health_tracker.widgets

import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import org.json.JSONObject
import java.util.Locale
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/** Statistics (F-HW-03): one exercise or value, chosen for each widget ([config]). */
fun Scope.stats(w: Int, h: Int, config: String): Node {
    val all = data.getJSONObject("stats")
    val items = all.getJSONObject("items")
    // The exercise may have been deleted.
    val key = config.takeIf { items.has(it) } ?: all.str("default").takeIf { items.has(it) } ?: "weight"
    val d = items.getJSONObject(key)
    val value = d.str("value")
    val unit = d.str("unit")
    val change = d.str("change")
    val records = d.objects("records")
    val isRecords = d.has("records")
    val empty = if (isRecords) records.isEmpty() else !d.has("line") && !d.has("bars")
    fun plot(axis: Boolean) = if (empty) row(mute(t("noData")), justify = Justify.CENTER) else Draw(0f, 20f) { p, r -> chart(p, r, d, axis) }

    val body = if (w == 1) {
        col(
            mute(d.str("short"), 10f, true, 2), number(value, if (value.length > 4) 17f else 21f), mute(unit, 10f).soft(),
            if (change.isEmpty()) null else text(change, 11f), gap = 4f, align = Align.CENTER, justify = Justify.CENTER,
        )
    } else if (h == 1) {
        val head = between(mute(d.str("title")).soft(), if (w > 2) mute(d.str("period")).soft() else null)
        val changeText = if (change.isEmpty()) null else text(change, 11f)
        val narrow = value.length + unit.length + change.length > 10
        when {
            w == 2 -> col(head, row(number(value, if (value.length > 4) 21f else 25f, unit), if (narrow) null else changeText, align = Align.BASELINE, gap = 5f),
                if (isRecords) mute(d.str("period")).soft() else plot(false).grow(), gap = 5f)
            isRecords -> col(head, space(), row(number(value, 30f, unit), changeText, align = Align.BASELINE), space())
            else -> col(head, row(
                col(space(), number(value, 27f), row(mute(unit).soft(), changeText, gap = 5f)).w(80f),
                plot(false).grow(), align = Align.STRETCH,
            ).grow(), gap = 6f)
        }
    } else {
        val big = if (w == 2) (if (value.length > 4) 26f else 34f) else 42f
        val facts = d.pairs("facts")
        val more = d.pairs("more")
        col(
            between(mute(d.str("title")).soft(), if (w > 2) mute(d.str("period")).soft() else null),
            row(number(value, big, unit), if (w > 2 && change.isNotEmpty()) text(change, 11f) else null, align = Align.BASELINE),
            if (w == 2) row(if (change.isEmpty()) null else text(change, 11f), mute((if (change.isEmpty()) "" else "· ") + d.str("period")).soft(), gap = 4f) else null,
            if (isRecords) Rows(records.map { r ->
                listRow(name(r.str("name"), if (w == 2) 12f else 13f).grow(), text(r.str("value"), if (w == 2) 12f else 13f), if (w > 2) Text(r.str("day"), 11f, c.mute, align = Align.END).soft().w(54f) else null)
            }, if (h == 4) 36f else 28f).grow() else plot(true).grow(),
            if (h > 2 && facts.isNotEmpty()) facts(facts) else null,
            if (h == 4 && more.isNotEmpty()) col(*more.map { factRow(it).h(28f) }.toTypedArray()) else null,
            gap = 8f,
        )
    }
    return body.tap(action("open/stat", "key" to key), d.str("title") + " " + value + " " + unit)
}

private fun Scope.chart(p: Painter, r: RectF, d: JSONObject, axis: Boolean) {
    val line = d.floats("line")
    val bars = d.floats("bars")
    val ys = line.ifEmpty { bars }
    if (ys.isEmpty() || r.height() < 8) return
    val goal = if (d.has("target")) d.optDouble("target").toFloat() else null
    val labels = d.strings("labels")
    val marks = d.optJSONArray("marks")?.let { a -> List(a.length()) { a.getInt(it) } } ?: emptyList()
    val isLine = line.isNotEmpty()
    // A far away target would press the curve flat.
    val spanOf = (ys.max() - ys.min()).coerceAtLeast(abs(ys.max()) * 0.02f)
    val shown = goal?.takeIf { !isLine || it > ys.min() - 3 * spanOf && it < ys.max() + 3 * spanOf }
    val all = if (shown != null) ys + shown else ys
    var lo = all.min()
    var hi = all.max()
    if (!isLine) { lo = min(0f, lo); hi = max(0f, hi) }
    val flat = hi - lo < 1e-4f
    val top = 5f
    val bottom = if (axis && labels.isNotEmpty() && !isLine) 14f else if (axis) 5f else 3f
    val small = Paint(Paint.ANTI_ALIAS_FLAG).apply { textSize = 10f; color = c.mute; typeface = p.fonts.regular }
    fun label(v: Float) = if (d.str("axis") == "time") "%d:%02d".format(Locale.US, v.toInt() / 60, v.toInt() % 60)
    else (if (abs(v) >= 100 || v == Math.rint(v.toDouble()).toFloat()) "%.0f" else "%.1f").format(Locale.US, v).replace(".", data.str("dec"))
    val left = if (axis && isLine) max(small.measureText(label(lo)), small.measureText(label(hi))) + 6f else 2f
    fun y(v: Float) = r.top + top + (r.height() - bottom - top) * (if (flat) 0.5f else (hi - v) / (hi - lo))
    val stroke = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = 1f }
    fun rule(v: Float, color: Int, dashed: Boolean) {
        stroke.color = color
        stroke.pathEffect = if (dashed) DashPathEffect(floatArrayOf(3f, 3f), 0f) else null
        p.canvas.drawLine(r.left + left, y(v), r.right, y(v), stroke)
    }
    if (axis && isLine) (if (flat) listOf(lo) else listOf(lo, hi)).forEach {
        rule(it, c.line, false)
        p.canvas.drawText(label(it), r.left, y(it) + 3.5f, small)
    }
    if (isLine) {
        shown?.let { rule(it, c.mute, true) }
        val n = ys.size
        fun x(i: Int) = if (n == 1) r.centerX() else r.left + left + 3 + (r.width() - left - 8) * i / (n - 1)
        val path = Path()
        ys.forEachIndexed { i, v -> if (i == 0) path.moveTo(x(i), y(v)) else path.lineTo(x(i), y(v)) }
        p.canvas.drawPath(path, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE; strokeWidth = 2f; color = c.accent; strokeJoin = Paint.Join.ROUND; strokeCap = Paint.Cap.ROUND
        })
        fun point(i: Int, radius: Float, color: Int) {
            p.round(x(i) - radius - 1.5f, y(ys[i]) - radius - 1.5f, 2 * radius + 3, 2 * radius + 3, radius + 1.5f, c.bg)
            p.round(x(i) - radius, y(ys[i]) - radius, 2 * radius, 2 * radius, radius, color)
        }
        if (n - 1 !in marks) point(n - 1, 3f, c.accent)
        marks.filter { it < n }.forEach { point(it, if (axis) 3.5f else 2.7f, c.amber) }
        return
    }
    val high = d.optJSONArray("high")
    val diverging = lo < 0
    val step = r.width() / ys.size
    val bw = min(22f, step - 2)
    val every = if ((labels.maxOfOrNull { small.measureText(it) } ?: 0f) + 3 > step) 2 else 1
    ys.forEachIndexed { i, v ->
        val a = min(y(v), y(0f))
        val bh = abs(y(v) - y(0f))
        val color = if (high?.optBoolean(i) == true) c.amber else c.accent
        if (v != 0f) {
            // Weeks: the running one stands out. Days: today isn't over yet.
            val last = i == ys.size - 1
            val faded = !diverging && if (goal == null) !last else last
            p.round(r.left + i * step + (step - bw) / 2, a, bw, max(2f, bh), min(3f, bw / 3), if (faded) color and 0xFFFFFF or (0x80 shl 24) else color)
        }
        if (bottom > 5f && i < labels.size && (ys.size - 1 - i) % every == 0) p.canvas.drawText(labels[i], r.left + (i + .5f) * step - small.measureText(labels[i]) / 2, r.bottom - 2, small)
    }
    // Above the columns, so the target stays visible.
    shown?.let { stroke.strokeWidth = 1.2f; stroke.color = c.mute; stroke.pathEffect = DashPathEffect(floatArrayOf(3f, 3f), 0f); p.canvas.drawLine(r.left, y(it), r.right, y(it), stroke) }
    if (diverging) { stroke.pathEffect = null; stroke.color = c.mute; p.canvas.drawLine(r.left, y(0f), r.right, y(0f), stroke) }
}
