package app.healthtracker.health_tracker.widgets

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Typeface
import android.net.Uri
import android.widget.RemoteViews
import app.healthtracker.health_tracker.MainActivity
import app.healthtracker.health_tracker.R
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONException
import org.json.JSONObject
import java.util.Calendar
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/** `kind` is the name of the Dart enum HomeWidgetKind. */
enum class Kind(val kind: String, val provider: Class<out WidgetProvider>) {
    FOOD("food", FoodWidgetProvider::class.java),
    WORKOUT("workout", WorkoutWidgetProvider::class.java),
    STATS("stats", StatsWidgetProvider::class.java),
    MONTH("month", MonthWidgetProvider::class.java),
    MUSCLES("muscles", MuscleWidgetProvider::class.java),
    DAY_SET("daySet", DaySetWidgetProvider::class.java),
    PROGRESS_SET("progressSet", ProgressSetWidgetProvider::class.java);

    companion object {
        fun of(name: String?) = entries.firstOrNull { it.kind == name }
    }
}

/** Draws the widgets from the snapshot the app stored (lib/core/home_widgets/data/widget_snapshot.dart). */
object WidgetUpdater {
    private const val GAP = 12f
    // The sizes the design was made for, in dp (mockups/07-widgets.html).
    private val designW = floatArrayOf(57f, 130f, 203f, 276f)
    private val designH = floatArrayOf(102f, 220f, 338f, 456f)

    fun snapshot(context: Context): JSONObject? = try {
        HomeWidgetPlugin.getData(context).getString("snapshot", null)?.let { JSONObject(it) }
    } catch (_: JSONException) {
        null
    }

    private fun loadFonts(context: Context) {
        if (runCatching { Current.fonts }.isSuccess) return
        fun font(n: String) = runCatching { Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/Inter-$n.ttf") }.getOrDefault(Typeface.DEFAULT)
        Current.fonts = Fonts(font("Light"), font("Regular"), font("Medium"))
    }

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val data = snapshot(context)
        for (k in Kind.entries) {
            for (id in manager.getAppWidgetIds(ComponentName(context, k.provider))) update(context, manager, k, id, data)
        }
        refreshAtMidnight(context)
    }

    fun update(context: Context, manager: AppWidgetManager, kind: Kind, id: Int, data: JSONObject?) {
        val o = manager.getAppWidgetOptions(id)
        val portrait = context.resources.configuration.orientation != Configuration.ORIENTATION_LANDSCAPE
        fun size(k: String, other: Int) = o.getInt(k, 0).takeIf { it > 0 } ?: other
        val sets = kind == Kind.DAY_SET || kind == Kind.PROGRESS_SET
        val w = size(if (portrait) AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, if (sets) 276 else 203)
        val h = size(if (portrait) AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, if (sets) 500 else 220)
        manager.updateAppWidget(id, views(context, kind, WidgetState(context).config(id), w.toFloat(), h.toFloat(), data))
    }

    fun views(context: Context, kind: Kind, config: String, w: Float, h: Float, data: JSONObject?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_root)
        views.removeAllViews(R.id.widget_zones)
        val m = context.resources.displayMetrics
        // Android refuses pictures that need more than 1.5 screens together. Both colour modes are always sent: no
        // broadcast tells a widget that the phone switched, but the launcher then picks the other layout (layout-night).
        val most = 0.6f * m.widthPixels * m.heightPixels
        val scale = min(m.density, sqrt(most / (w * h)))
        var zones = emptyList<Zone>()
        for (dark in listOf(false, true)) {
            val (picture, z) = draw(context, kind, config, w, h, scale, dark, data)
            views.setImageViewBitmap(if (dark) R.id.widget_dark else R.id.widget_light, picture)
            zones = z
        }
        // Later ones lie on top: small buttons come before the card they are on.
        zones.reversed().forEach { z ->
            val v = RemoteViews(context.packageName, R.layout.widget_zone)
            val k = m.density / scale
            v.setViewPadding(
                R.id.widget_zone_box, (z.rect.left * k).toInt(), (z.rect.top * k).toInt(),
                max(0f, (w * scale - z.rect.right) * k).toInt(), max(0f, (h * scale - z.rect.bottom) * k).toInt(),
            )
            v.setOnClickPendingIntent(R.id.widget_zone, intent(context, z.action))
            v.setContentDescription(R.id.widget_zone, z.label)
            views.addView(R.id.widget_zones, v)
        }
        return views
    }

    private fun intent(context: Context, action: String): PendingIntent {
        val uri = Uri.parse("htwidget://$action")
        if (action.startsWith("open/")) return HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri)
        val i = Intent(context, WidgetActionReceiver::class.java).setData(uri)
        return PendingIntent.getBroadcast(context, 0, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    /** The picture of one widget, [w] × [h] dp; the zones are in its pixels. */
    fun draw(
        context: Context, kind: Kind, config: String, w: Float, h: Float, scale: Float, dark: Boolean, data: JSONObject?,
        issues: MutableList<String>? = null,
    ): Pair<Bitmap, List<Zone>> {
        loadFonts(context)
        val bitmap = Bitmap.createBitmap(max(1, (w * scale).toInt()), max(1, (h * scale).toInt()), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        canvas.scale(scale, scale)
        val p = Painter(canvas, Current.fonts)
        val colors = Colors(dark)
        val scope = data?.takeIf { it.optBoolean("onboarded") }?.let { Scope(it, WidgetState(context), colors) }
        fun card(k: Kind, cfg: String, x: Float, y: Float, cw: Float, ch: Float) {
            canvas.save()
            canvas.translate(x, y)
            card(context, p, scope, colors, k, cfg, cw, ch)
            canvas.restore()
        }
        when (kind) {
            Kind.DAY_SET, Kind.PROGRESS_SET -> {
                // Three rows of cards; the upper ones are twice as high when there is room.
                val parts = floatArrayOf(2f, 2f, 1f).takeIf { two(h, 5f) } ?: floatArrayOf(2f, 1f, 1f).takeIf { two(h, 4f) } ?: floatArrayOf(1f, 1f, 1f)
                val unit = (h + GAP) / parts.sum()
                val half = (w - GAP) / 2
                val y1 = parts[0] * unit
                val y2 = y1 + parts[1] * unit
                val h0 = y1 - GAP
                val h1 = parts[1] * unit - GAP
                if (kind == Kind.DAY_SET) {
                    card(Kind.FOOD, "", 0f, 0f, w, h0)
                    card(Kind.WORKOUT, "", 0f, y1, half, h1)
                    card(Kind.MUSCLES, "", half + GAP, y1, half, h1)
                    card(Kind.STATS, config, 0f, y2, w, h - y2)
                } else {
                    card(Kind.WORKOUT, "", 0f, 0f, w, h0)
                    card(Kind.STATS, "weight", 0f, y1, half, h1)
                    card(Kind.STATS, "kcal", half + GAP, y1, half, h1)
                    card(Kind.MONTH, "", 0f, y2, w, h - y2)
                }
            }
            else -> card(kind, config, 0f, 0f, w, h)
        }
        issues?.addAll(p.issues)
        return bitmap to p.zones
    }

    private fun two(h: Float, rows: Float) = 2 * (h + GAP) / rows - GAP >= 0.8f * designH[1]

    private fun card(context: Context, p: Painter, scope: Scope?, colors: Colors, kind: Kind, config: String, w: Float, h: Float) {
        // Cells differ from launcher to launcher, so what counts is the room. A bit smaller than designed is fine.
        var cols = designW.indexOfLast { w >= it * 0.92f }.coerceAtLeast(0) + 1
        var rows = designH.indexOfLast { h >= it * 0.8f }.coerceAtLeast(0) + 1
        // Sizes without a design of their own show the next smaller one.
        if (kind == Kind.MUSCLES) {
            cols = max(2, cols)
            if (cols == 2) rows = min(3, rows)
        } else {
            if (cols == 1) rows = 1
            if (cols == 2) rows = min(2, rows)
        }
        val k = min(w / designW[cols - 1], h / designH[rows - 1]).coerceIn(0.7f, 1.15f)
        val cw = w / k
        val ch = h / k
        p.canvas.save()
        p.canvas.scale(k, k)
        p.round(0f, 0f, cw, ch, if (cols == 1) 18f else 22f, colors.bg)
        val padX = if (cols == 1) 5f else 14f
        val padY = if (cols == 1) 8f else 12f
        // Keep a smaller design together instead of stretching it over the whole height.
        val limit = if (rows < 4 && (cols == 1 || cols == 2)) designH[rows - 1] * 1.25f else Float.MAX_VALUE
        val used = min(ch, limit)
        val node = scope?.render(kind, config, cols, rows) ?: openApp(context, colors, cols)
        node.paint(p, padX, (ch - used) / 2 + padY, cw - 2 * padX, used - 2 * padY)
        p.canvas.restore()
    }

    private fun Scope.render(kind: Kind, config: String, w: Int, h: Int) = when (kind) {
        Kind.FOOD -> food(w, h, config)
        Kind.WORKOUT -> workout(w, h)
        Kind.STATS -> stats(w, h, config)
        Kind.MONTH -> month(w, h)
        else -> muscles(w, h)
    }

    /** Before the first start of the app there is nothing to show. */
    private fun openApp(context: Context, c: Colors, cols: Int): Node {
        val s = context.getString(R.string.widget_open_app)
        return col(Text(s, if (cols == 1) 9f else 12f, c.mute, lines = 6, align = Align.CENTER), justify = Justify.CENTER).tap("open/app", s)
    }

    /** Runs the app's code in the background, without opening it. */
    fun callApp(context: Context, action: String) = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("htwidget://$action")).send()

    fun isOld(data: JSONObject?): Boolean {
        val n = Calendar.getInstance()
        val today = "%04d-%02d-%02d".format(java.util.Locale.US, n.get(Calendar.YEAR), n.get(Calendar.MONTH) + 1, n.get(Calendar.DAY_OF_MONTH))
        return data != null && data.str("day") != today
    }

    /** A new day changes everything: meals start empty, and another workout may be due. Inexact, so no permission is needed. */
    private fun refreshAtMidnight(context: Context) {
        val at = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_MONTH, 1)
            set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 1); set(Calendar.SECOND, 0)
        }
        val i = PendingIntent.getBroadcast(
            context, 0, Intent(context, WidgetRefreshReceiver::class.java).setAction(WidgetRefreshReceiver.NEW_DAY),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        context.getSystemService(AlarmManager::class.java).set(AlarmManager.RTC, at.timeInMillis, i)
    }
}
