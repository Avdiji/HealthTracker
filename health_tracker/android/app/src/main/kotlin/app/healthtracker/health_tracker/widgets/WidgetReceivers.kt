package app.healthtracker.health_tracker.widgets

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle

open class WidgetProvider(private val kindName: String) : AppWidgetProvider() {
    private val kind get() = Kind.of(kindName)!!

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val data = WidgetUpdater.snapshot(context)
        ids.forEach { WidgetUpdater.update(context, manager, kind, it, data) }
        // After a restart, or when the alarm at midnight came late.
        if (WidgetUpdater.isOld(data)) WidgetUpdater.callApp(context, "refresh")
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        WidgetUpdater.update(context, manager, kind, id, WidgetUpdater.snapshot(context))

    override fun onDeleted(context: Context, ids: IntArray) = WidgetState(context).forget(ids).let { }
}

class FoodWidgetProvider : WidgetProvider("food")
class WorkoutWidgetProvider : WidgetProvider("workout")
class StatsWidgetProvider : WidgetProvider("stats")
class MonthWidgetProvider : WidgetProvider("month")
class MuscleWidgetProvider : WidgetProvider("muscles")
class DaySetWidgetProvider : WidgetProvider("daySet")
class ProgressSetWidgetProvider : WidgetProvider("progressSet")

/** Buttons that don't open the app. `do/…` only changes the widget, `save/…` runs the app's code in the background. */
class WidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val uri = intent.data ?: return
        val state = WidgetState(context)
        val data = WidgetUpdater.snapshot(context) ?: return
        val workout = data.getJSONObject("workout")
        if (uri.host == "save") {
            // One at a time: the next tap should see the result of this one.
            if (state.busy) return
            val action = uri.toString().removePrefix("htwidget://")
            state.setPending(action)
            WidgetUpdater.updateAll(context)
            WidgetUpdater.callApp(context, action)
            return
        }
        when (uri.lastPathSegment) {
            "meal" -> state.pickMeal(uri.getQueryParameter("i")?.toIntOrNull() ?: 0)
            "ask" -> state.setAsk(workout, uri.getQueryParameter("m"))
            "back" -> state.setAsk(workout, null)
            "step" -> state.step(workout, uri.getQueryParameter("f") ?: "", uri.getQueryParameter("d")?.toIntOrNull() ?: 0)
        }
        WidgetUpdater.updateAll(context)
    }
}

/** Redraws everything: after the app stored new data, on a new day and after a change of the clock. */
class WidgetRefreshReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            NEW_DAY, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> {
                WidgetUpdater.updateAll(context)
                if (WidgetUpdater.isOld(WidgetUpdater.snapshot(context))) WidgetUpdater.callApp(context, "refresh")
            }
            else -> {
                WidgetState(context).setPending(null)
                WidgetUpdater.updateAll(context)
            }
        }
    }

    companion object {
        const val NEW_DAY = "app.healthtracker.NEW_DAY"
    }
}

/** A widget added from inside the app arrives here with its id. */
class WidgetPinnedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0)
        val config = intent.getStringExtra("config") ?: return
        if (id != 0) WidgetState(context).setConfig(id, config)
        WidgetUpdater.updateAll(context)
    }
}
