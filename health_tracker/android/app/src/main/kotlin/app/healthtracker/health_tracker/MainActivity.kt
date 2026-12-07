package app.healthtracker.health_tracker

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import androidx.core.content.FileProvider
import androidx.core.text.HtmlCompat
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
                            call.argument<String>("package") ?: "",
                            call.argument<String>("text") ?: "",
                            call.argument<String>("path"),
                            call.argument<String>("mimeType"),
                        ),
                    )
                } catch (e: Exception) {
                    result.success("failed:${e.javaClass.simpleName}: ${e.message}")
                }
                else -> result.notImplemented()
            }
        }
        // Installed versionName (set from the release tag via --build-name), reported to Claude over MCP.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "version" -> result.success(packageManager.getPackageInfo(packageName, 0).versionName)
                else -> result.notImplemented()
            }
        }
    }

    /**
     * F-AI-08: sends the file and instruction straight to one app (Claude), never through the share chooser.
     * Returns "ok", "not_installed", "missing_file", "unsupported:<mime>" or "failed:<reason>".
     */
    private fun send(pkg: String, text: String, path: String?, mimeType: String?): String {
        if (!isInstalled(pkg)) return "not_installed"
        val intent = Intent(Intent.ACTION_SEND).apply {
            setPackage(pkg)
            putExtra(Intent.EXTRA_TEXT, text)
            // A fresh task, so the file lands in a new chat and not in whatever chat was open.
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        }
        if (path == null) {
            intent.type = "text/plain"
            if (!accepts(intent)) return "unsupported:text/plain"
        } else {
            val src = File(path)
            if (!src.exists()) return "missing_file"
            val dir = File(cacheDir, "handoff").apply { mkdirs() }
            dir.listFiles()?.forEach { it.delete() }
            val mime = mimeType ?: "application/octet-stream"

            // Try the real type first; HTML becomes plain text; anything else goes as a generic file.
            var file = src.copyTo(File(dir, src.name), overwrite = true)
            intent.type = mime
            if (!accepts(intent) && mime == "text/html") {
                file = File(dir, src.nameWithoutExtension + ".txt").apply { writeText(htmlToText(src.readText())) }
                intent.type = "text/plain"
            }
            if (!accepts(intent)) intent.type = "*/*"
            if (!accepts(intent)) return "unsupported:$mime"

            val uri = FileProvider.getUriForFile(this, "$packageName.handoff", file)
            intent.putExtra(Intent.EXTRA_STREAM, uri)
            intent.clipData = ClipData.newRawUri(file.name, uri)
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        return try {
            startActivity(intent)
            "ok"
        } catch (e: ActivityNotFoundException) {
            "unsupported:${intent.type}"
        }
    }

    private fun isInstalled(pkg: String): Boolean = try {
        packageManager.getPackageInfo(pkg, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    @Suppress("DEPRECATION")
    private fun accepts(intent: Intent): Boolean = packageManager.queryIntentActivities(intent, 0).isNotEmpty()

    /** Readable text from an HTML page; table cells are kept apart, rows on their own lines. */
    private fun htmlToText(html: String): String {
        val cleaned = html
            .replace(Regex("(?is)<(script|style|noscript|svg)[^>]*>.*?</\\1>"), " ")
            .replace(Regex("(?i)</t[dh]>"), " | ")
            .replace(Regex("(?i)</tr>"), "<br>")
        return HtmlCompat.fromHtml(cleaned, HtmlCompat.FROM_HTML_MODE_COMPACT).toString()
            .lines()
            .map { it.replace(Regex("[ \\t\\u00A0]+"), " ").trim().removeSuffix("|").trim() }
            .filter { it.isNotEmpty() }
            .joinToString("\n")
    }

    companion object {
        private const val HANDOFF_CHANNEL = "app.healthtracker/handoff"
        private const val APP_CHANNEL = "app.healthtracker/app"
    }
}
