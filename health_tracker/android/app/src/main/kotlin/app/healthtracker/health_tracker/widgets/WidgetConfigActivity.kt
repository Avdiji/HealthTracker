package app.healthtracker.health_tracker.widgets

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import org.json.JSONObject

/** Asked when a widget is placed, and again through "Widget settings" of the launcher: what it should show. */
class WidgetConfigActivity : Activity() {
    @Suppress("DEPRECATION")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0)
        val manager = AppWidgetManager.getInstance(this)
        val provider = manager.getAppWidgetInfo(id)?.provider?.className
        val kind = Kind.entries.firstOrNull { it.provider.name == provider }
        // Leaving without a choice keeps the widget, with what fits best.
        setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id))
        val data = WidgetUpdater.snapshot(this)
        if (kind == null || data == null || !data.optBoolean("onboarded")) return finish()

        val dark = resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
        val c = Colors(dark)
        val state = WidgetState(this)
        val current = state.config(id)
        val t = data.getJSONObject("t")
        fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
        fun font(n: String) = Typeface.createFromAsset(assets, "flutter_assets/assets/fonts/Inter-$n.ttf")
        val list = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(28), dp(28), dp(28), dp(28)) }
        fun add(text: String, size: Float, color: Int, weight: String, height: Int) = TextView(this).apply {
            this.text = text
            textSize = size
            setTextColor(color)
            typeface = font(weight)
            gravity = Gravity.CENTER_VERTICAL
            minHeight = dp(height)
            list.addView(this, LinearLayout.LayoutParams(-1, -2))
        }
        add(t.optString(if (kind == Kind.FOOD) "pickFood" else "pickStat"), 22f, c.text, "Regular", 56)
        options(kind, data).forEach { (value, label) ->
            list.addView(View(this).apply { setBackgroundColor(c.line) }, LinearLayout.LayoutParams(-1, dp(1)))
            val on = value == current
            add(label, 16f, if (on) c.accent else c.text, if (on) "Medium" else "Regular", 54).apply {
                isSelected = on
                setOnClickListener {
                    state.setConfig(id, value)
                    WidgetUpdater.update(this@WidgetConfigActivity, manager, kind, id, data)
                    finish()
                }
            }
        }
        val scroll = ScrollView(this).apply { setBackgroundColor(c.bg); isFillViewport = true; clipToPadding = false; addView(list) }
        scroll.setOnApplyWindowInsetsListener { v, i ->
            if (Build.VERSION.SDK_INT >= 30) {
                val b = i.getInsets(WindowInsets.Type.systemBars())
                v.setPadding(b.left, b.top, b.right, b.bottom)
            }
            i
        }
        // The colour also lies behind the system bars.
        window.decorView.setBackgroundColor(c.bg)
        window.addFlags(android.view.WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        window.statusBarColor = android.graphics.Color.TRANSPARENT
        window.navigationBarColor = android.graphics.Color.TRANSPARENT
        if (Build.VERSION.SDK_INT >= 30) window.setDecorFitsSystemWindows(false)
        setContentView(scroll)
        if (Build.VERSION.SDK_INT >= 30 && !dark) {
            val light = android.view.WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or android.view.WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS
            window.insetsController?.setSystemBarsAppearance(light, light)
        }
    }

    private fun options(kind: Kind, data: JSONObject): List<Pair<String, String>> {
        val t = data.getJSONObject("t")
        if (kind == Kind.FOOD) {
            return listOfNotNull("add" to t.optString("addFood"), if (data.optBoolean("ai")) "mic" to t.optString("dictate") else null, "barcode" to t.optString("barcode"))
        }
        val items = data.getJSONObject("stats").getJSONObject("items")
        return items.keys().asSequence().map { it to items.getJSONObject(it).let { s -> s.str("option").ifEmpty { s.str("title") } } }.toList()
    }
}
