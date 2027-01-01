package app.healthtracker.health_tracker.widgets

import android.content.Context
import org.json.JSONObject
import java.util.Calendar

/** What only the widgets know: the picked meal, an open question, changed weights, and what is being saved right now. */
class WidgetState(context: Context) {
    private val p = context.getSharedPreferences("widget_state", Context.MODE_PRIVATE)

    class Input(val weight: Double, val reps: Int, val seconds: Int, val distance: Double)

    /** The picked meal for an hour, after that the one that fits the time of day. */
    fun meal(data: JSONObject): Int {
        if (System.currentTimeMillis() - p.getLong("mealAt", 0) < HOUR) return p.getInt("meal", 0)
        return data.getJSONArray("mealAt").getInt(Calendar.getInstance().get(Calendar.HOUR_OF_DAY))
    }

    fun pickMeal(i: Int) = p.edit().putInt("meal", i).putLong("mealAt", System.currentTimeMillis()).apply()

    private fun planned(d: JSONObject) = d.str("id") + "/" + d.str("planDay")

    /** "skip" or "move" while that question is open for this workout. */
    fun ask(d: JSONObject): String? {
        if (d.str("state") != "plan" && d.str("state") != "missed") return null
        if (p.getString("askFor", null) != planned(d) || System.currentTimeMillis() - p.getLong("askAt", 0) > HOUR) return null
        return p.getString("ask", null)
    }

    fun setAsk(d: JSONObject, what: String?) =
        p.edit().putString("ask", what).putString("askFor", planned(d)).putLong("askAt", System.currentTimeMillis()).apply()

    private fun setKey(d: JSONObject) = "${d.optInt("session")}/${d.optInt("exercise")}/${d.optInt("done")}"

    /** The values for the next set: prefilled by the app, until they are changed here. */
    fun input(d: JSONObject): Input {
        val o = p.getString("input", null)?.let { JSONObject(it) }?.takeIf { it.optString("for") == setKey(d) } ?: d
        return Input(o.optDouble("weight"), o.optInt("reps"), o.optInt("seconds"), o.optDouble("distance"))
    }

    fun step(d: JSONObject, field: String, by: Int) {
        val v = input(d)
        // In tenths, so 0.1 + 0.2 stays a round number.
        fun add(x: Double, s: Double) = Math.rint(maxOf(0.0, x + by * s) * 100) / 100
        val o = JSONObject().put("for", setKey(d))
            .put("weight", if (field == "weight") add(v.weight, d.optDouble("weightStep", 2.5)) else v.weight)
            .put("reps", if (field == "reps") maxOf(1, v.reps + by) else v.reps)
            .put("seconds", if (field == "seconds") maxOf(0, v.seconds + by * (if (d.str("type") == "distance") 60 else 15)) else v.seconds)
            .put("distance", if (field == "distance") add(v.distance, 0.5) else v.distance)
        p.edit().putString("input", o.toString()).apply()
    }

    // A save is over as soon as the app publishes new data; the limit is only for the case that it never does.
    val busy get() = p.getString("pending", null) != null && System.currentTimeMillis() - p.getLong("pendingAt", 0) < 12_000
    fun isPending(action: String) = busy && p.getString("pending", null) == action
    fun setPending(action: String?) = p.edit().putString("pending", action).putLong("pendingAt", System.currentTimeMillis()).commit()

    fun config(id: Int): String = p.getString("config_$id", null) ?: ""
    fun setConfig(id: Int, v: String) = p.edit().putString("config_$id", v).commit()
    fun forget(ids: IntArray) = p.edit().apply { ids.forEach { remove("config_$it") } }.apply()

    private companion object {
        const val HOUR = 3_600_000L
    }
}
