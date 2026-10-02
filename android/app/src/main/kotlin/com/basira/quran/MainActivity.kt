package com.basira.quran

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import android.util.Log
import androidx.core.content.IntentCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : AudioServiceActivity() {

    companion object {
        private const val TAG = "LessonIntent"
        // نفس الـ string الموجود في Dart بالظبط
        private const val CHANNEL = "com.basira/file_intent"
    }

    private var pendingFilePath: String? = null
    private var channel: MethodChannel? = null

    // منع Flutter من استخدام content:// URI كـ initial route
    override fun getInitialRoute(): String = "/"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        if (intent == null) {
            Log.d(TAG, "handleIntent: intent is null")
            return
        }

        Log.d(TAG, "handleIntent: action=${intent.action}")

        val uri: Uri? = when (intent.action) {
            Intent.ACTION_VIEW -> {
                val u = intent.data ?: intent.clipData?.getItemAt(0)?.uri
                Log.d(TAG, "ACTION_VIEW uri=$u")
                u
            }

            Intent.ACTION_SEND -> {
                val u = IntentCompat.getParcelableExtra(
                    intent, Intent.EXTRA_STREAM, Uri::class.java
                ) ?: intent.clipData?.getItemAt(0)?.uri
                Log.d(TAG, "ACTION_SEND uri=$u")
                u
            }

            Intent.ACTION_SEND_MULTIPLE -> {
                val u = IntentCompat.getParcelableArrayListExtra(
                    intent, Intent.EXTRA_STREAM, Uri::class.java
                )?.firstOrNull()
                Log.d(TAG, "ACTION_SEND_MULTIPLE uri=$u")
                u
            }

            else -> null
        }

        if (uri == null) {
            Log.d(TAG, "handleIntent: no uri found")
            return
        }

        // ✅ حوّل الـ content:// لمسار ملف حقيقي في الـ cache
        val filePath = resolveToFilePath(uri)
        Log.d(TAG, "resolved file path: $filePath")

        if (filePath == null) {
            Log.e(TAG, "Failed to resolve URI to file path")
            return
        }

        pendingFilePath = filePath
        sendFileToFlutter(filePath)
    }

    /**
     * لو الـ URI من نوع content:// → ينسخ الملف للـ cache ويرجع المسار.
     * لو file:// → يرجّع المسار مباشرة.
     */
    private fun resolveToFilePath(uri: Uri): String? {
        return try {
            if (uri.scheme == "file") {
                return uri.path
            }

            val fileName = getDisplayName(uri)
                ?: "shared_${System.currentTimeMillis()}.talqeen"

            // ضمان إن الملف له امتداد .talqeen
            val safeName = if (fileName.lowercase().endsWith(".talqeen")) {
                fileName
            } else {
                "$fileName.talqeen"
            }

            val destFile = File(cacheDir, safeName)

            contentResolver.openInputStream(uri)?.use { input ->
                destFile.outputStream().use { output ->
                    input.copyTo(output)
                }
            } ?: return null

            Log.d(TAG, "Copied to cache: ${destFile.absolutePath}")
            destFile.absolutePath
        } catch (e: Exception) {
            Log.e(TAG, "resolveToFilePath failed", e)
            null
        }
    }

    private fun getDisplayName(uri: Uri): String? {
        var name: String? = null
        try {
            contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (nameIndex >= 0 && cursor.moveToFirst()) {
                    name = cursor.getString(nameIndex)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "getDisplayName failed", e)
        }
        return name
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialFile" -> {
                        Log.d(TAG, "getInitialFile → $pendingFilePath")
                        result.success(pendingFilePath)
                        pendingFilePath = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun sendFileToFlutter(path: String) {
        Log.d(TAG, "sendFileToFlutter: $path  (channel ready=${channel != null})")
        channel?.invokeMethod("onFileIntent", path)
    }

    override fun onDestroy() {
        channel?.setMethodCallHandler(null)
        channel = null
        super.onDestroy()
    }
}