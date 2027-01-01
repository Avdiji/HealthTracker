package app.healthtracker.health_tracker.widgets

/** Food (F-HW-01): log a saved item to the picked meal, or open the form, the microphone, Ask AI or the scanner. */
fun Scope.food(w: Int, h: Int, config: String): Node {
    val f = data.getJSONObject("food")
    val picked = state.meal(data)
    val m = meal(picked)
    fun open(where: String, id: String = m.str("id")) = action("open/$where", "meal" to id)
    fun mic(size: Float = 36f) = if (ai) round(Icons.mic, open("dictate"), t("dictate"), size = size) else null
    fun star(size: Float = 36f) = if (ai) round(Icons.ai, open("ai"), t("askAi"), size = size) else null
    fun code() = round(Icons.barcode, open("barcode"), t("barcode"))
    fun head(size: Float, right: Node? = null) = between(number(f.str("value"), size, if (w == 2) f.str("short") else f.str("label")).tap("open/food", f.str("label")), right)
    fun tile(i: Int, pick: Boolean, height: Float): Node {
        val x = meal(i)
        val on = i == picked
        val kcal = x.str("kcal")
        val center = w == 2
        return col(
            text(x.str("name"), 9.5f, c.mute, center = center).soft(),
            if (kcal.isEmpty()) text("＋", 13f, c.accent, 500, center = center) else text(kcal, 13f, center = center).soft(),
            justify = Justify.CENTER,
        ).h(height).pad(if (center) 3f else 6f).grow().run {
            if (on) fill(c.soft, 12f) else line(c.line, 12f)
        }.tap(if (pick) action("do/meal", "i" to i) else open("entry", x.str("id")), x.str("name"))
    }
    fun meals(cols: Int, pick: Boolean, height: Float = 46f): Node =
        if (cols == 4) row(*Array(4) { tile(it, pick, height) }, gap = 6f)
        else col(row(tile(0, pick, height), tile(1, pick, height), gap = 6f), row(tile(2, pick, height), tile(3, pick, height), gap = 6f), gap = 6f)

    val add = t("addFood") + " · " + m.str("name")
    if (w == 1) {
        val button = when {
            config == "mic" && ai -> round(Icons.mic, open("dictate"), t("dictate"), true)
            config == "barcode" -> round(Icons.barcode, open("barcode"), t("barcode"), true)
            else -> round(Icons.plus, open("entry"), add, true)
        }
        return col(mute(m.str("name"), 10f).soft(), button, text(f.str("value"), 10f), gap = 6f, align = Align.CENTER, justify = Justify.CENTER)
    }
    if (h == 1) {
        val plus = pill("", open("entry"), Icons.plus, height = if (w == 2) 32f else 36f).apply { label = add }.grow()
        return when (w) {
            2 -> col(mute(m.str("name")).soft(), head(22f), space(), row(plus, mic(32f) ?: code()), gap = 2f)
            3 -> col(head(26f), space(), row(pill("＋ " + m.str("name"), open("entry")).grow(), mic(), star() ?: code()), gap = 4f)
            else -> col(head(24f, row(mic(30f), star(30f)).takeIf { ai } ?: round(Icons.barcode, open("barcode"), t("barcode"), size = 30f)), space(), meals(4, false, 39f), gap = 4f)
        }
    }
    if (h == 2 && w < 4) {
        val last = if (ai) row(fitPill(t("askAi"), open("ai"), Icons.ai, if (w == 3) 87f else 58f, true, always = w == 3).grow(), mic(), if (w == 3) code() else null)
        else pill(t("barcode"), open("barcode"), Icons.barcode, true)
        return col(head(if (w == 2) 25f else 30f), space(), meals(2, false), space(), last, gap = 6f)
    }
    val undo = f.optJSONObject("undo")
    val rows = f.objects("saved").map { s ->
        if (undo != null && undo.optInt("saved") == s.optInt("id")) {
            val a = action("save/undo", "entry" to undo.optInt("entry"))
            listRow(mute(t("logged"), 13f).soft().grow(), text(t("undo"), 13f, c.accent, 500)).tap(a, t("undo")).apply { if (state.isPending(a)) alpha = 0.4f }
        } else {
            val a = action("save/log", "saved" to s.optInt("id"), "meal" to picked)
            listRow(name(s.str("name")).grow(), mute(s.str("kcal"))).tap(a, s.str("name") + " → " + m.str("name")).apply { if (state.isPending(a)) alpha = 0.4f }
        }
    }
    val protein = if (h == 4 || w == 4 && h == 3) col(between(mute(t("protein")), text(f.str("protein"), 11f)), bar(f.optDouble("proteinPart").toFloat()), gap = 4f) else null
    return col(
        head(30f, if (h == 2) row(mic(), star()).takeIf { ai } ?: code() else null),
        protein,
        meals(if (w == 4) 4 else 2, true),
        col(
            between(mute(t("saved") + " → " + m.str("name")).soft(), link("＋ " + t("new"), open("entry"), 20f)).h(20f),
            Rows(rows, 36f).grow(),
        ).grow(),
        if (h > 2) between(star(), mic(), if (ai) round(Icons.camera, open("photo"), t("photo")) else null, if (ai) code() else pill(t("barcode"), open("barcode"), Icons.barcode, true).grow()) else null,
        gap = 8f,
    )
}
