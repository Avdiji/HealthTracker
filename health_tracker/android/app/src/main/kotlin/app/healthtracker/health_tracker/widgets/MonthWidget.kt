package app.healthtracker.health_tracker.widgets

import kotlin.math.min

/** Month (F-HW-04): a heat map of the days; a dot marks a workout. One cell high it shows this week. */
fun Scope.month(w: Int, h: Int): Node {
    val d = data.getJSONObject("month")
    val week = d.strings("week")
    val today = d.optInt("weekToday")
    val gap = if (w == 2) 2f else if (h == 1) 4f else 3f

    /** o = on target, a = over, u = under, n = nothing logged, f = future, x = other month; capital = with a workout. */
    fun cells(codes: List<String>, now: Int, g: Float, dots: Boolean = true) = Draw(0f, 9f) { p, r ->
        val rows = (codes.size + 6) / 7
        val cw = (r.width() - 6 * g) / 7
        val ch = (r.height() - (rows - 1) * g) / rows
        codes.forEachIndexed { i, code ->
            val k = code.lowercase()
            if (k == "x") return@forEachIndexed
            val x = r.left + i % 7 * (cw + g)
            val y = r.top + i / 7 * (ch + g)
            val rad = min(4f, ch / 3)
            if (k == "f") p.outline(x, y, cw, ch, rad, c.line)
            else p.round(x, y, cw, ch, rad, when (k) { "o" -> c.accent; "a" -> c.amber; "u" -> c.under; else -> c.line })
            if (i == now) p.outline(x, y, cw, ch, rad, c.text, 1.5f)
            if (dots && code != k) p.round(x + cw / 2 - 2.5f, y + ch / 2 - 2.5f, 5f, 5f, 2.5f, if (k == "u" || k == "n") c.text else c.bg)
        }
    }
    val letters = row(*d.strings("letters").map { mute(it, 10f, true).grow() }.toTypedArray(), gap = gap)
    val body = if (w == 1) {
        col(
            mute(t("week"), 10f).soft(), number(d.str("weekCount"), 26f), mute(d.str("weekLabel"), 9.5f).soft(),
            row(cells(week, -1, 1.5f, false).h(9f).grow()).let { col(it, align = Align.STRETCH) }.w(47f), gap = 4f, align = Align.CENTER, justify = Justify.CENTER,
        )
    } else if (h == 1) {
        col(between(mute(t("thisWeek")).soft(), text(if (w == 2) d.str("weekCount") else d.str("weekText"), 11f)), letters, cells(week, today, gap).grow(), gap = 5f)
    } else {
        val codes = d.strings("cells")
        val rows = codes.size / 7
        val averages = d.strings("averages")
        val side = 38f
        col(
            between(number(d.str("count"), if (w == 2) 26f else 32f, d.str("countLabel"), 11f), if (w > 2) mute(d.str("name")) else null),
            if (w == 4) row(letters.grow(), Text(t("kcal"), 10f, c.mute, align = Align.END).w(side), gap = 10f) else letters,
            row(
                cells(codes, d.optInt("today"), gap).grow(),
                if (w == 4) col(*averages.map { a -> Text(a, 11f, if (a == "–") c.mute else c.text, align = Align.END).grow() }.toTypedArray()).w(side) else null,
                gap = 10f, align = Align.STRETCH,
            ).grow().maxH(rows * (if (w == 2) 30f else 56f)),
            if (h > 2) legend(if (w == 3) 175f else 248f) else null,
            if (h > 2) facts(d.pairs("facts")) else null,
            gap = 8f, justify = Justify.BETWEEN,
        )
    }
    return body.tap("open/month", d.str("name"))
}

private fun Scope.legend(room: Float): Node {
    fun item(mark: Node, s: String) = row(mark, mute(s, 10f).soft(), gap = 4f).soft()
    fun square(color: Int) = Draw(8f, 8f) { p, r -> p.round(r.left, r.top, 8f, 8f, 2f, color) }.w(8f).h(8f)
    val items = arrayOf(
        item(square(c.accent), t("onTarget")), item(square(c.amber), t("overTarget")), item(square(c.under), t("underTarget")), item(dot(c.text, 5f), t("workout")),
    )
    val one = between(*items, gap = 6f)
    if (one.size(Float.MAX_VALUE / 4).w <= room) return one
    return col(row(items[0].grow(), items[1].grow()), row(items[2].grow(), items[3].grow()), gap = 4f)
}
