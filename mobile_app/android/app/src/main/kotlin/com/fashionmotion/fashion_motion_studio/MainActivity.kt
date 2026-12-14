package com.fashionmotion.fashion_motion_studio

import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.fashionmotion/studio"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getFilesDir" -> {
                        result.success(applicationContext.filesDir.absolutePath)
                    }
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val subject = call.argument<String>("subject") ?: "TikTok Fashion Studio"
                        val intent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_SUBJECT, subject)
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        startActivity(Intent.createChooser(intent, "Bagikan"))
                        result.success(true)
                    }
                    "openUrl" -> {
                        val url = call.argument<String>("url") ?: ""
                        if (url.isNotEmpty()) {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            startActivity(intent)
                            result.success(true)
                        } else {
                            result.error("INVALID_URL", "URL kosong", null)
                        }
                    }
                    "downloadVideo" -> {
                        val url = call.argument<String>("url") ?: ""
                        val filename = call.argument<String>("filename") ?: "tiktok_ref.mp4"
                        if (url.isEmpty()) {
                            result.error("INVALID_URL", "URL video kosong", null)
                        } else {
                            val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
                            val request = DownloadManager.Request(Uri.parse(url)).apply {
                                setTitle(filename)
                                setDescription("Mengunduh video referensi tanpa watermark")
                                setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
                                setDestinationInExternalPublicDir(
                                    Environment.DIRECTORY_DOWNLOADS,
                                    "MotionControlRefs/$filename"
                                )
                            }
                            val downloadId = dm.enqueue(request)
                            result.success(downloadId.toString())
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
