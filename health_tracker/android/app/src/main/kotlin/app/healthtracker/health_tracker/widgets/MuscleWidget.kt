package app.healthtracker.health_tracker.widgets

import android.graphics.Paint
import android.graphics.Path

// Half a body each, mirrored at x = 50; the figure lies in the box 8, 4 to 92, 206.
private const val DELT = "M33 37C25 37 21 43 21 52C25 52 30 49 33 44Z"
private const val ARM = "M21 54C26 54 29 51 31 50C31 58 29 66 26 72C22 72 19 70 18 68C18 62 19 57 21 54Z"
private const val FORE = "M17 71C20 73 23 74 26 74C25 84 21 94 17 101L12 99C12 89 14 78 17 71Z"
private const val CALF = "M34 149C31 160 32 176 36 194L42 194C45 180 46 162 44 149C41 151 37 151 34 149Z"

private fun parts(vararg p: Pair<String, String>) = p.map { (m, d) -> m to parsePath(d) }

private val FRONT = parts(
    "traps" to "M45 30L34 36L45 37Z", "shoulders" to DELT,
    "chest" to "M49 39L35 38C33 44 33 50 36 54C41 57 47 56 49 53Z", "biceps" to ARM, "forearms" to FORE,
    "abs" to "M49 57L41 58C40 68 41 82 43 95L49 99Z",
    "obliques" to "M39 57L35 57C36 66 36 76 34 86C36 91 39 94 41 95C39 82 38 68 39 57Z",
    "quads" to "M33 90C29 104 29 124 34 143C38 147 43 146 45 143C48 128 49 114 48 102C43 99 37 96 33 90Z", "calves" to CALF,
)
private val BACK = parts(
    "traps" to "M49 29L45 30L34 36L42 46L49 60Z", "shoulders" to DELT,
    "back" to "M41 47L34 42C33 52 35 66 38 78L49 84L49 62Z", "triceps" to ARM, "forearms" to FORE,
    "lowerBack" to "M38 80L49 86L49 97L36 92Z",
    "glutes" to "M35 94L49 99L49 116C43 121 34 119 31 113C31 106 32 99 35 94Z",
    "hamstrings" to "M31 117C36 122 43 122 48 119C48 130 46 138 44 145C40 147 36 146 34 144C31 135 30 126 31 117Z", "calves" to CALF,
)
private val LIMBS = Path().apply {
    addOval(9.5f, 101f, 16.5f, 111f, Path.Direction.CW)
    addOval(33f, 196f, 43f, 204f, Path.Direction.CW)
}

/** Muscle balance (F-HW-05): sets per muscle in the last 7 days, the stronger the coral the more sets. */
fun Scope.muscles(w: Int, h: Int): Node {
    val d = data.getJSONObject("muscles")
    val sets = d.getJSONObject("sets")
    val least = d.objects("least")
    fun figure(front: Boolean, height: Float) = Draw(height * 84 / 202, height) { p, r ->
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val k = r.height() / 202
        p.canvas.save()
        p.canvas.translate(r.left + (r.width() - 84 * k) / 2 - 8 * k, r.top - 4 * k)
        p.canvas.scale(k, k)
        paint.color = c.coral[0]
        p.canvas.drawOval(41f, 5f, 59f, 27f, paint)
        repeat(2) { side ->
            p.canvas.save()
            if (side == 1) { p.canvas.translate(100f, 0f); p.canvas.scale(-1f, 1f) }
            paint.color = c.coral[0]
            p.canvas.drawPath(LIMBS, paint)
            (if (front) FRONT else BACK).forEach { (m, path) -> paint.color = c.sets(sets.optInt(m)); p.canvas.drawPath(path, paint) }
            p.canvas.restore()
        }
        p.canvas.restore()
    }.w(height * 84 / 202)
    fun rows(most: Int = 20) = Rows(least.map { m ->
        val n = m.optInt("n")
        listRow(dot(c.sets(n)), name(m.str("name"), if (w == 2) 12f else 13f).grow(), if (w == 3 && h > 2) bar(n / 14f, c.coral[0], c.coral[3]).w(50f) else null, mute("$n"), gap = if (w == 2) 5f else 8f)
    }, 28f, most)
    val key = row(
        mute(t("sets"), 10f),
        *listOf("0", "1–4", "5–9", "10+").mapIndexed { i, s ->
            row(Draw(8f, 8f) { p, r -> p.round(r.left, r.top, 8f, 8f, 2f, c.coral[i]) }.w(8f).h(8f), mute(s, 10f), gap = 4f)
        }.toTypedArray(),
        gap = 9f,
    )
    val first = least.first()
    val title = mute(if (w == 2) t("last7") else t("muscles7")).soft()
    fun both(most: Float) = (if (w == 2) 116f.coerceAtMost(most) else most).let { height -> row(figure(true, height), figure(false, height), gap = 4f, justify = Justify.EVENLY) }
    val body = when {
        h == 1 && w == 2 -> both(78f)
        h == 1 -> row(
            figure(true, 78f), figure(false, 78f),
            if (w == 4) col(mute(t("last7"), 10f).soft(), rows(2), gap = 4f).grow()
            else col(mute(t("leastTrained"), lines = 2), name(first.str("name"), 17f), mute(first.str("text")), gap = 2f).grow(),
            gap = 14f,
        )
        w == 2 && h == 2 -> col(title, space(), both(128f), space(), row(mute(t("least") + ":"), name(first.str("name"), 11f), gap = 4f), gap = 4f)
        w == 2 -> col(title, both(128f), rows().grow(), gap = 8f)
        w == 4 && h == 2 -> col(title, row(figure(true, 140f), figure(false, 140f), rows(5).grow(), gap = 14f), space(), key, gap = 6f)
        h == 2 -> col(title, both(142f), space(), key, gap = 6f)
        else -> col(title, both(if (h == 3) 166f else if (w == 4) 236f else 200f), rows().grow(), key, gap = 8f)
    }
    return body.tap("open/muscles", t("muscles7"))
}
