package app.healthtracker.health_tracker

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HANDOFF_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "send" -> try {
                    result.success(
                        send(
                            call.argument<String>("package") ?: return@setMethodCallHandler result.success(false),
                            call.argument<String>("text") ?: "",
                            call.argument<String>("path"),
                            call.argument<String>("mimeType"),
                        ),
                    )
                } catch (e: Exception) {
                    result.error("handoff_failed", e.message, null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** F-AI-08: sends the file and instruction straight to one app (Claude), without the share chooser. */
    private fun send(pkg: String, text: String, path: String?, mimeType: String?): Boolean {
        val intent = Intent(Intent.ACTION_SEND).apply {
            setPackage(pkg)
            putExtra(Intent.EXTRA_TEXT, text)
        }
        if (path == null) {
            intent.type = "text/plain"
        } else {
            val src = File(path)
            if (!src.exists()) return false
            // Copy into the FileProvider folder; only the latest hand-off file is kept.
            val dir = File(cacheDir, "handoff").apply { mkdirs() }
            dir.listFiles()?.forEach { it.delete() }
            val copy = src.copyTo(File(dir, src.name), overwrite = true)
            val uri = FileProvider.getUriForFile(this, "$packageName.handoff", copy)
            intent.type = mimeType ?: contentResolver.getType(uri) ?: "*/*"
            intent.putExtra(Intent.EXTRA_STREAM, uri)
            intent.clipData = ClipData.newRawUri(src.name, uri)
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        return try {
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    companion object {
        private const val HANDOFF_CHANNEL = "app.healthtracker/handoff"
    }
}
