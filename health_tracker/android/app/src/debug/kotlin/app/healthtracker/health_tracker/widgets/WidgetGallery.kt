package app.healthtracker.health_tracker.widgets

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.util.Log
import org.json.JSONObject
import java.io.File

/**
 * Debug builds only: draws every widget in every size from the JSON files in `files/gallery/` and logs what does not
 * fit. `adb shell am broadcast -n app.healthtracker.health_tracker/.widgets.WidgetGallery`, see docs/Filestructure.md §6e.
 */
class WidgetGallery : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val dir = File(context.filesDir, "gallery")
        val only = intent.getStringExtra("kind")
        val slim = setOf("1x2", "1x3", "1x4", "2x3", "2x4")
        dir.listFiles { f -> f.name.endsWith(".json") }?.sorted()?.forEach { f ->
            val data = JSONObject(f.readText())
            for (k in Kind.entries) {
                if (only != null && k.kind != only) continue
                val set = k == Kind.DAY_SET || k == Kind.PROGRESS_SET
                val configs = if (k == Kind.STATS) data.getJSONObject("stats").getJSONObject("items").keys().asSequence().toList() else listOf("")
                for (config in configs) for (w in 1..4) for (h in 1..5) {
                    val size = "${w}x$h"
                    if (set && (w < 4 || h < 3) || !set && h > 4) continue
                    if (k == Kind.MUSCLES && (w == 1 || size == "2x4") || k != Kind.MUSCLES && size in slim) continue
                    for (dark in listOf(false, true)) {
                        val issues = mutableListOf<String>()
                        val (b, _) = WidgetUpdater.draw(context, k, config, 73f * w - 16, 118f * h - 16, 2f, dark, data, issues)
                        val name = listOf(f.nameWithoutExtension, k.kind, config.replace(':', '-'), size, if (dark) "dark" else "light").filter { it.isNotEmpty() }.joinToString("_")
                        if (intent.getBooleanExtra("save", true)) File(dir, "$name.png").outputStream().use { b.compress(Bitmap.CompressFormat.PNG, 100, it) }
                        if (!dark) issues.forEach { Log.i("WidgetGallery", "$name $it") }
                    }
                }
            }
        }
        Log.i("WidgetGallery", "finished")
    }
}
