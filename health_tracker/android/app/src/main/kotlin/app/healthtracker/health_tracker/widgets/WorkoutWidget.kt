package app.healthtracker.health_tracker.widgets

import org.json.JSONObject
import java.util.Locale

/** Workout (F-HW-02): start, log or skip every set, finish, skip or move the planned workout. */
fun Scope.workout(w: Int, h: Int): Node {
    val d = data.getJSONObject("workout")
    val rowHeight = if (h == 4) 36f else 28f
    return when (d.str("state")) {
        "run" -> running(d, w, h, rowHeight)
        "done" -> finished(d, w, h, rowHeight)
        "none" -> col(
            if (w == 1) null else name(t("workout"), 17f, weight = 500),
            space(),
            if (w == 1) round(Icons.plus, "open/train", t("openApp"), true) else pill(t("openApp"), "open/train", quiet = true),
            if (w == 1) mute(t("workout"), 10f).soft() else null,
            gap = 6f, align = if (w == 1) Align.CENTER else Align.STRETCH,
        )
        else -> {
            // Questions need room for two buttons.
            val ask = state.ask(d).takeIf { h > 1 || w > 2 }
            if (ask != null) question(d, ask, w, h) else planned(d, w, h, rowHeight)
        }
    }
}

private fun Scope.exercises(d: JSONObject, w: Int, rowHeight: Float, current: Int = -1): Node = Rows(
    // A running workout shows the part of the list around the current exercise.
    d.objects("exercises").mapIndexed { i, e -> i to e }.let { all ->
        if (current > 1) all.drop(current - 1) + all.take(current - 1) else all
    }.map { (i, e) ->
        val progress = e.str("progress")
        listRow(
            if (w > 2) dot(c.category(e.str("cat"))) else null,
            name(e.str("name"), if (w == 2) 12f else 13f, if (e.optBoolean("complete")) c.mute else c.text, if (i == current) 500 else 400).grow(),
            mute(progress.ifEmpty { if (w > 2) e.str("detail") else e.str("short") }),
            gap = if (w == 2) 5f else 8f,
        )
    },
    rowHeight,
)

private fun Scope.split(d: JSONObject): Node? {
    val parts = d.pairs("split")
    if (parts.isEmpty()) return null
    return row(
        *parts.map { (k, n) -> Draw(0f, 4f) { p, r -> p.round(r.left, r.top, r.width(), 4f, 2f, c.category(k)) }.h(4f).grow(n.toFloat()) }.toTypedArray(),
        gap = 2f,
    )
}

private fun Scope.planned(d: JSONObject, w: Int, h: Int, rowHeight: Float): Node {
    val st = d.str("state")
    val start = action("save/start", "workout" to d.optInt("id"))
    val startText = if (st == "next") t("startEarly") else t("start")
    val canMove = st == "plan" || st == "missed"
    val color = if (st == "missed") c.warn else if (st == "plan") c.accent else c.mute
    if (w == 1) {
        return col(name(d.str("name"), 12f), round(Icons.play, start, startText, st != "next"), mute(d.str("whenShort"), 10f).soft(), gap = 6f, align = Align.CENTER, justify = Justify.CENTER)
    }
    fun links(width: Float?) = if (!canMove) emptyArray() else arrayOf(
        link(t("move"), "do/ask?m=move", size = if (w == 3 && h == 1) 11f else if (w == 2) 11.5f else 13f),
        link(t("skip"), "do/ask?m=skip", size = if (w == 3 && h == 1) 11f else if (w == 2) 11.5f else 13f),
    ).onEach { if (width == null) it.grow() else it.pad(2f).soft() }
    if (h == 1) {
        val moves = if (w > 2) links(0f) else emptyArray()
        return col(
            between(name(d.str("name"), if (w == 2) 13f else 17f), row(dot(color), mute(if (w == 2) d.str("whenShort") else d.str("when")).soft(), gap = 5f).soft()),
            space(),
            row(
                fitPill(if (w == 3 && st == "next") t("start") else startText, start, Icons.play, moves.fold(if (w == 2) 102f else if (w == 3) 175f else 248f) { room, l -> room - 8f - l.size(1000f).w }, st == "next").grow(),
                *moves,
            ),
        )
    }
    val go = pill(startText, start, Icons.play, st == "next")
    val after = d.pairs("after")
    return col(
        row(dot(color), mute(d.str("when")).soft()),
        name(d.str("name"), if (w == 2) 17f else 22f),
        if (h == 2) mute(d.str("count") + " · " + d.str("sets")).soft() else null,
        split(d),
        exercises(d, w, rowHeight).grow(),
        if (h == 4 && after.isNotEmpty()) col(mute(t("after")), *after.take(2).map { (n, day) -> listRow(name(n).grow(), mute(day)).h(28f) }.toTypedArray()) else null,
        if (w == 4) row(go.grow(), *links(0f)) else go,
        if (w == 4 || !canMove) null else row(*links(null)),
        gap = if (h == 2) 6f else 8f,
    )
}

private fun Scope.question(d: JSONObject, ask: String, w: Int, h: Int): Node {
    val id = d.optInt("id")
    val day = d.str("planDay")
    val q = name(if (ask == "skip") d.str("skipQ") else d.str("moveQ"), if (w == 2) 15f else if (h == 1) 13f else 19f)
    fun move(to: String) = action("save/move", "workout" to id, "planDay" to day, "to" to to)
    val size = if (h == 1 && w == 3) 11f else 13f
    val buttons = if (ask == "skip") listOf(
        pill(t("skip"), action("save/skip", "workout" to id, "planDay" to day), size = size),
        pill(t("keep"), "do/back", quiet = true, size = size),
    ) else listOfNotNull(
        if (d.str("state") == "missed") pill(t("today"), move("today"), quiet = true, size = size) else null,
        pill(t("tomorrow"), move("tomorrow"), quiet = true, size = size),
        pill(t("otherDay"), action("open/move", "workout" to id), quiet = true, size = size),
    )
    val back = if (ask == "move") link(t("back"), "do/back", 22f, 11f) else null
    if (h == 1) {
        return col(between(q, back), space(), row(*buttons.onEach { it.pad(4f).grow() }.toTypedArray(), gap = 5f))
    }
    val tight = w == 2 && h == 2
    return col(q, if (ask == "skip" && !tight) mute(t("orderStays"), lines = 2) else null, space(), *buttons.toTypedArray(), back, gap = if (tight) 6f else 8f)
}

private fun Scope.finished(d: JSONObject, w: Int, h: Int, rowHeight: Float): Node {
    val facts = d.pairs("facts")
    val detail = action("open/stat", "key" to "workouts")
    if (w == 1) {
        return col(
            row(icon(Icons.check, c.accent), justify = Justify.CENTER).w(36f).h(36f).fill(c.soft, 18f),
            text(d.str("name"), 11f).soft(), mute(t("done"), 10f).soft(), gap = 4f, align = Align.CENTER, justify = Justify.CENTER,
        ).tap(detail, t("doneToday"))
    }
    val head = between(name(d.str("name"), if (w == 2) 15f else if (h == 1) 17f else 22f), icon(Icons.check, c.accent))
    val next = d.str("next").let { if (it.isEmpty()) null else mute(it).soft() }
    return when {
        h == 1 && w == 2 -> col(head, space(), mute(d.str("logged"), 12f).soft())
        h == 1 -> col(head, space(), facts(facts))
        w == 2 -> col(head, mute(t("doneToday")), Rows(facts.map { factRow(it) }, 28f).grow(), next, gap = 8f)
        else -> col(head, mute(t("doneToday")), facts(facts), exercises(d, w, rowHeight).grow(), next, gap = 8f)
    }.tap(detail, t("doneToday"))
}

private fun Scope.running(d: JSONObject, w: Int, h: Int, rowHeight: Float): Node {
    val session = d.optInt("session")
    if (!d.has("current")) {
        return if (w == 1) col(round(Icons.plus, "open/session", t("openApp"), true), align = Align.CENTER, justify = Justify.CENTER)
        else col(name(d.str("name"), 17f), space(), pill(t("openApp"), "open/session"), gap = 6f)
    }
    val v = state.input(d)
    val type = d.str("type")
    val done = d.optInt("done")
    val target = d.optInt("target")
    val dec = data.str("dec")
    val log = action(
        "save/set", "session" to session, "exercise" to d.optInt("exercise"), "done" to done,
        "weight" to v.weight, "reps" to v.reps, "seconds" to v.seconds, "distance" to v.distance,
    )
    fun n(x: Double) = (if (x == Math.rint(x)) "%.0f" else if (x * 10 == Math.rint(x * 10)) "%.1f" else "%.2f").format(Locale.US, x).replace(".", dec)
    fun clock(s: Int) = "%d:%02d".format(Locale.US, s / 60, s % 60)
    val short = when (type) {
        "repsWeight" -> n(v.weight) + " × " + v.reps
        "reps" -> v.reps.toString() + " " + t("reps")
        "time" -> clock(v.seconds)
        else -> n(v.distance) + " " + d.str("distanceUnit")
    }
    if (w == 1) {
        return col(mute(d.str("exerciseName"), 10f, true, 2), round(Icons.check, log, t("logSet") + " · " + short, true), text(short, 10f).soft(), gap = 6f, align = Align.CENTER, justify = Justify.CENTER)
    }
    val title = name(d.str("exerciseName"), if (h > 1 && w > 2) 16f else if (h > 1) 14f else 13f, weight = 500).tap("open/session", d.str("exerciseName"))
    val marks = d.strings("marks")
    val dots = row(
        *Array(minOf(target, 10)) { i ->
            Draw(7f, 7f) { p, r -> if (i < done) p.round(r.left, r.top, 7f, 7f, 3.5f, if (marks.getOrNull(i) == "skip") c.line else c.accent) else p.outline(r.left, r.top, 7f, 7f, 3.5f, c.accent, 1.5f) }.w(7f).h(7f)
        },
        gap = 4f,
    )
    fun skip(height: Float, size: Float = 13f) =
        if (d.optBoolean("canSkip")) link(t("skip"), action("save/skipSet", "session" to session, "exercise" to d.optInt("exercise"), "done" to done), height, size).pad(2f).soft() else null
    fun stepper(field: String, value: String, unit: String, size: Float): Node {
        val less = if (field == "weight") t("lessWeight") else if (field == "reps") t("lessReps") else "− $unit"
        val more = if (field == "weight") t("moreWeight") else if (field == "reps") t("moreReps") else "+ $unit"
        return between(
            step(Icons.minus, "do/step?f=$field&d=-1", less, size),
            col(
                Text(value, if (w == 2) 17f else if (h == 1) 18f else 22f, c.text, 300, align = Align.CENTER, lineHeight = 1f, spacing = -0.03f),
                mute(unit, 9.5f, true).soft(), gap = 1f,
            ).soft(),
            step(Icons.plus, "do/step?f=$field&d=1", more, size), gap = 2f,
        )
    }
    val small = if (h == 1 || w == 2) 28f else 34f
    val steppers = when (type) {
        "repsWeight" -> listOf(stepper("weight", n(v.weight), t("weightUnit"), small), stepper("reps", "${v.reps}", t("reps"), small))
        "reps" -> listOf(stepper("reps", "${v.reps}", t("reps"), small))
        "time" -> listOf(stepper("seconds", clock(v.seconds), t("time"), small))
        else -> listOf(stepper("distance", n(v.distance), d.str("distanceUnit"), small), stepper("seconds", if (v.seconds == 0) "–" else clock(v.seconds), t("time"), small))
    }
    if (h == 1) {
        val head = between(title, if (w > 2) row(dots, skip(26f, 12f), gap = 8f) else mute(d.str("setShort")))
        return when (w) {
            2 -> col(head, space(), pill(short, log, Icons.check).apply { label = t("logSet") + " · " + short })
            3 -> col(head, space(), between(text(if (type == "repsWeight") n(v.weight) + " " + t("weightUnit") + " × " + v.reps else short, 19f, weight = 300).soft(), round(Icons.check, log, t("logSet"), true)))
            else -> col(head, space(), row(*steppers.onEach { it.grow(if (it === steppers[0]) 1.3f else 1f) }.toTypedArray(), round(Icons.check, log, t("logSet"), true), gap = 8f))
        }
    }
    val foot = if (h > 2) row(
        if (d.optBoolean("canUndo")) link(t("undo"), action("save/unset", "session" to session)).grow() else null,
        link(t("finish"), action("save/finish", "session" to session)).grow(),
    ) else null
    return col(
        between(title, if (w > 2) mute(d.str("setOf")) else null),
        dots,
        if (w == 4) row(*steppers.onEach { it.grow(if (it === steppers[0]) 1.2f else 1f) }.toTypedArray(), gap = 18f) else col(*steppers.toTypedArray(), gap = if (h == 2) 6f else 8f),
        pill(t("logSet"), log).apply { label = t("logSet") + " · " + short }.let { if (w > 2) row(it.grow(), skip(36f)) else it },
        if (w == 2) skip(24f, 11.5f) else null,
        exercises(d, w, rowHeight, d.optInt("current")).grow(),
        foot,
        gap = if (h == 2) 7f else 8f,
    )
}
