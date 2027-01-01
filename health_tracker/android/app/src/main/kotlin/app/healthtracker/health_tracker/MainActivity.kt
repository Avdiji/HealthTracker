package app.healthtracker.health_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.graphics.Bitmap
import android.os.Build
import app.healthtracker.health_tracker.widgets.Kind
import app.healthtracker.health_tracker.widgets.WidgetPinnedReceiver
import app.healthtracker.health_tracker.widgets.WidgetUpdater
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Installed versionName (set from the release tag via --build-name).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "version" -> result.success(packageManager.getPackageInfo(packageName, 0).versionName)
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL).setMethodCallHandler { call, result ->
            val manager = AppWidgetManager.getInstance(this)
            val kind = Kind.of(call.argument<String>("kind"))
            when (call.method) {
                "canPin" -> result.success(manager.isRequestPinAppWidgetSupported)
                "pin" -> {
                    val done = Intent(this, WidgetPinnedReceiver::class.java).putExtra("config", call.argument<String>("config"))
                    // The launcher adds the id of the new widget, so this one has to be changeable.
                    val mutable = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
                    val callback = PendingIntent.getBroadcast(this, 0, done, PendingIntent.FLAG_UPDATE_CURRENT or mutable)
                    result.success(manager.requestPinAppWidget(ComponentName(this, kind!!.provider), null, callback))
                }
                "preview" -> {
                    // 73 and 118 dp per cell, the sizes the widgets were designed in.
                    val w = call.argument<Int>("columns")!! * 73f - 16f
                    val h = call.argument<Int>("rows")!! * 118f - 16f
                    val data = WidgetUpdater.snapshot(this)
                    val (picture, _) = WidgetUpdater.draw(this, kind!!, "", w, h, 3f, call.argument<Boolean>("dark")!!, data)
                    val out = ByteArrayOutputStream()
                    picture.compress(Bitmap.CompressFormat.PNG, 100, out)
                    result.success(out.toByteArray())
                }
                else -> result.notImplemented()
            }
        }
    }

    companion object {
        private const val APP_CHANNEL = "app.healthtracker/app"
        private const val WIDGET_CHANNEL = "app.healthtracker/widgets"
    }
}
