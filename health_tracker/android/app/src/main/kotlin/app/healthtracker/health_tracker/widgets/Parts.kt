package app.healthtracker.health_tracker.widgets

import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.net.Uri
import org.json.JSONArray
import org.json.JSONObject

/** Colours of the "Calm Timeline" design, the same as in lib/config/theme.dart. */
class Colors(dark: Boolean) {
    private fun of(light: String, dark: String, isDark: Boolean) = Color.parseColor(if (isDark) dark else light)

    val bg = of("#FBFCFC", "#121817", dark)
    val text = of("#15201E", "#E8EFED", dark)
    val mute = of("#8A9694", "#76837F", dark)
    val line = of("#E6EAE9", "#222B2A", dark)
    val accent = of("#0F9D8A", "#3DD6C0", dark)
    val soft = of("#E3F4F1", "#163430", dark)
    val warn = of("#E0684B", "#FF8A6C", dark)
    val amber = of("#E3A23B", "#F0B45A", dark)
    val under = of("#BFE3DC", "#1D4A45", dark)
    private val categories = mapOf(
        "legs" to of("#257DE0", "#338CED", dark),
        "push" to of("#EE7FAC", "#E24D8B", dark),
        "pull" to of("#6A4CE2", "#9887EF", dark),
        "core" to of("#F2A600", "#D28E05", dark),
        "cardio" to of("#00B894", "#00A888", dark),
    )

    fun category(name: String) = categories[name] ?: mute

    /** Muscle balance: coral for 0, 1–4, 5–9 and 10+ sets. */
    val coral = intArrayOf(
        of("#FDE4DC", "#41241D", dark),
        of("#F8B8A4", "#843E2C", dark),
        of("#EE7F5C", "#CB5D3E", dark),
        of("#CF4526", "#FF9574", dark),
    )

    fun sets(n: Int) = coral[if (n == 0) 0 else if (n < 5) 1 else if (n < 10) 2 else 3]
}

object Icons {
    val plus = parsePath("M12 5L12 19M5 12L19 12")
    val check = parsePath("M5 12.5L9.5 17L19 7.5")
    val play = parsePath("M8 5.5L8 18.5L18.5 12Z")
    val ai = parsePath("M12 3.5C12.8 8.5 15 11 20.5 12C15 13 12.8 15.5 12 20.5C11.2 15.5 9 13 3.5 12C9 11 11.2 8.5 12 3.5Z")
    val barcode = parsePath("M4 6L4 18M8 6L8 18M11 6L11 18M15 6L15 18M17.5 6L17.5 18M20.5 6L20.5 18")
    val camera = parsePath("M4 8L7.5 8L9 5.5L15 5.5L16.5 8L20 8L20 19L4 19Z O12 13 3.3")
    val mic = parsePath("R9 3.5 6 11 3 M5.5 11.5C5.5 15.09 8.41 18 12 18C15.59 18 18.5 15.09 18.5 11.5M12 18L12 21")
    val minus = parsePath("M6 12L18 12")
}

fun JSONObject.str(k: String): String = if (isNull(k)) "" else optString(k)
fun JSONObject.objects(k: String): List<JSONObject> = optJSONArray(k)?.let { a -> List(a.length()) { a.getJSONObject(it) } } ?: emptyList()
fun JSONObject.strings(k: String): List<String> = optJSONArray(k)?.let { a -> List(a.length()) { a.getString(it) } } ?: emptyList()
fun JSONObject.floats(k: String): List<Float> = optJSONArray(k)?.let { a -> List(a.length()) { a.getDouble(it).toFloat() } } ?: emptyList()

/** Label and value, as the app sends them: `["Protein", "148 g"]`. */
fun JSONObject.pairs(k: String): List<Pair<String, String>> =
    optJSONArray(k)?.let { a -> List(a.length()) { i -> (a.get(i) as JSONArray).let { it.getString(0) to it.getString(1) } } } ?: emptyList()

/** What every widget needs to draw itself, and the small parts they share. */
class Scope(val data: JSONObject, val state: WidgetState, val c: Colors) {
    private val texts = data.getJSONObject("t")
    fun t(k: String): String = texts.optString(k)
    val ai = data.optBoolean("ai")

    fun text(s: String, size: Float = 13f, color: Int = c.text, weight: Int = 400, lines: Int = 1, center: Boolean = false) =
        Text(s, size, color, weight, lines, if (center) Align.CENTER else Align.START)

    fun mute(s: String, size: Float = 11f, center: Boolean = false, lines: Int = 1) = text(s, size, c.mute, lines = lines, center = center)

    /** A name of any length, cut with "…" when it is too long. */
    fun name(s: String, size: Float = 13f, color: Int = c.text, weight: Int = 400) = text(s, size, color, weight).soft()

    /** The big thin number with its small unit. */
    fun number(v: String, size: Float, unit: String = "", unitSize: Float = 12f): Node {
        val n = Text(v, size, c.text, 300, lineHeight = 1f, spacing = -0.04f)
        return if (unit.isEmpty()) n else row(n, mute(unit, unitSize).soft(), gap = 4f, align = Align.BASELINE).soft()
    }

    fun icon(path: Path, color: Int, size: Float = 18f, solid: Boolean = false) = Draw(size, size) { p, r ->
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = if (solid) Paint.Style.FILL else Paint.Style.STROKE
            strokeWidth = 1.7f
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
        }
        p.canvas.save()
        p.canvas.translate(r.left, r.top)
        p.canvas.scale(size / 24f, size / 24f)
        p.canvas.drawPath(path, paint)
        p.canvas.restore()
    }.w(size).h(size)

    /** Shown faintly while the app saves what was tapped. */
    private fun <T : Node> T.busy(action: String) = apply { if (state.isPending(action)) alpha = 0.4f }

    /** Round button. [main] is the one that stands out. */
    fun round(path: Path, action: String, label: String, main: Boolean = false, size: Float = 36f): Node {
        val solid = path === Icons.play
        return row(icon(path, if (main) c.bg else c.accent, if (solid) 16f else 18f, solid), justify = Justify.CENTER)
            .w(size).h(size).fill(if (main) c.accent else c.soft, size / 2).tap(action, label).busy(action)
    }

    fun step(path: Path, action: String, label: String, size: Float): Node =
        row(icon(path, c.text, 15f), justify = Justify.CENTER).w(size).h(size).line(c.line, size / 2).tap(action, label)

    /** Wide button. */
    fun pill(label: String, action: String, icon: Path? = null, quiet: Boolean = false, height: Float = 36f, size: Float = 13f): Node {
        val color = if (quiet) c.accent else c.bg
        val img = icon?.let { icon(it, color, if (it === Icons.play) 14f else 18f, it === Icons.play) }
        return row(img, if (label.isEmpty()) null else text(label, size, color, 500).soft(), gap = 6f, justify = Justify.CENTER)
            .h(height).pad(8f).fill(if (quiet) c.soft else c.accent, height / 2).tap(action, label).busy(action)
    }

    /** The button with its text if that fits into [room], otherwise only with its icon. */
    fun fitPill(label: String, action: String, icon: Path, room: Float, quiet: Boolean = false, always: Boolean = true): Node {
        val full = pill(label, action, if (always) icon else null, quiet)
        if (full.size(Float.MAX_VALUE / 4).w * 0.85f <= room) return full
        return pill("", action, icon, quiet).apply { this.label = label }
    }

    fun link(label: String, action: String, height: Float = 32f, size: Float = 13f): Node =
        row(text(label, size, c.accent, 500).soft(), justify = Justify.CENTER).h(height).tap(action, label).busy(action)

    fun dot(color: Int, size: Float = 7f) = Draw(size, size) { p, r -> p.round(r.left, r.top, size, size, size / 2, color) }.w(size).h(size)

    fun bar(part: Float, back: Int = c.line, front: Int = c.accent) = Draw(Float.MAX_VALUE / 4, 3f) { p, r ->
        p.round(r.left, r.top, r.width(), 3f, 1.5f, back)
        if (part > 0) p.round(r.left, r.top, maxOf(3f, r.width() * minOf(1f, part)), 3f, 1.5f, front)
    }.h(3f)

    /** A line of a list, with a hairline above. */
    fun listRow(vararg kids: Node?, gap: Float = 8f): Node = HairlineRow(c.line, row(*kids, gap = gap))

    fun factRow(f: Pair<String, String>) = listRow(mute(f.first).soft().grow(), text(f.second))

    /** Values next to each other, each with its label below. */
    fun facts(list: List<Pair<String, String>>): Node = between(
        *list.map { (k, v) -> col(text(v, 15f).soft(), mute(k, 10f).soft()).soft() }.toTypedArray(), align = Align.START,
    )

    fun meal(i: Int): JSONObject = data.getJSONObject("food").objects("meals")[i]
}

/** A row that draws the line between list entries. */
class HairlineRow(private val color: Int, private val content: Node) : Node() {
    override fun measure(maxW: Float) = Size(maxW, content.size(maxW).h)
    override fun draw(p: Painter, x: Float, y: Float, w: Float, h: Float) {
        p.round(x, y, w, 1f, 0f, color)
        content.paint(p, x, y + 1, w, h - 1)
    }
}

/** `save/log?saved=3&meal=1` */
fun action(path: String, vararg args: Pair<String, Any?>): String {
    val b = Uri.Builder()
    args.forEach { (k, v) -> if (v != null) b.appendQueryParameter(k, v.toString()) }
    val q = b.build().encodedQuery
    return if (q.isNullOrEmpty()) path else "$path?$q"
}
