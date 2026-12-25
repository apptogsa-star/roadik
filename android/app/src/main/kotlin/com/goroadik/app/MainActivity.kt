package com.goroadik.app
import android.content.Intent
import android.os.Bundle

import android.app.ActivityManager
import android.content.Context
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.Settings
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.ThreadFactory
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.max
import kotlin.math.roundToInt

class MainActivity : FlutterFragmentActivity() {
    private var mapSharing: IncomingMapShareBridge? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        mapSharing?.receive(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        mapSharing?.receive(intent)
    }
    private val thumbChannel = "com.goroadik.app/video_thumbnail"
    private val notificationSettingsChannel = "com.goroadik.app/notification_settings"
    private val mainHandler = Handler(Looper.getMainLooper())
    private val thumbExecutor: ExecutorService by lazy {
        val poolSize = computeSafePoolSize()
        val counter = AtomicInteger(1)
        val factory = ThreadFactory { runnable ->
            Thread({
                try {
                    Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND)
                } catch (_: Throwable) {
                }
                runnable.run()
            }, "roadik-thumb-${counter.getAndIncrement()}").apply {
                isDaemon = true
            }
        }
        Executors.newFixedThreadPool(poolSize, factory)
    }

    private fun computeSafePoolSize(): Int {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        val isLowRam = am?.isLowRamDevice == true
        if (isLowRam) return 2
        val cores = Runtime.getRuntime().availableProcessors()
        // Dart caps active extractions to 3; extra pool headroom ensures a single
        // slow/timed-out remote stream never starves subsequent extractions.
        return when {
            cores >= 6 -> 6
            cores >= 4 -> 4
            else -> 2
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        mapSharing = IncomingMapShareBridge(flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            notificationSettingsChannel
        ).setMethodCallHandler { call, result ->
            if (call.method != "openNotificationSettings") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            result.success(openAppNotificationSettings())
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            thumbChannel
        ).setMethodCallHandler { call, result ->
            if (call.method != "extractFrame") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val videoUrl = call.argument<String>("videoUrl")
            val outputPath = call.argument<String>("outputPath")
            val maxWidth = (call.argument<Int>("maxWidth") ?: 320).coerceIn(160, 480)

            if (videoUrl.isNullOrBlank() || outputPath.isNullOrBlank()) {
                result.success(null)
                return@setMethodCallHandler
            }

            try {
                thumbExecutor.execute {
                    val extracted = extractSingleFrame(videoUrl, outputPath, maxWidth)
                    mainHandler.post {
                        try {
                            result.success(extracted)
                        } catch (_: Throwable) {
                        }
                    }
                }
            } catch (_: Throwable) {
                result.success(null)
            }
        }
    }

    private fun extractSingleFrame(
        videoUrl: String,
        outputPath: String,
        maxWidth: Int
    ): String? {
        val outFile = File(outputPath)
        if (outFile.exists() && outFile.length() > 0) {
            return outFile.absolutePath
        }
        outFile.parentFile?.mkdirs()

        val retriever = MediaMetadataRetriever()
        var bitmap: Bitmap? = null
        var scaled: Bitmap? = null
        val tempFile = File("${outFile.absolutePath}.${System.nanoTime()}.tmp")
        try {
            retriever.setDataSource(
                videoUrl,
                mapOf("User-Agent" to "RoadikAndroid/1.0")
            )
            bitmap = decodeFastKeyframe(retriever, maxWidth)
            val source = bitmap ?: return null

            val longest = max(source.width, source.height)
            val targetBitmap = if (longest > maxWidth && maxWidth > 0) {
                val scale = maxWidth.toFloat() / longest.toFloat()
                val w = max(1, (source.width * scale).roundToInt())
                val h = max(1, (source.height * scale).roundToInt())
                scaled = Bitmap.createScaledBitmap(source, w, h, true)
                scaled!!
            } else {
                source
            }

            FileOutputStream(tempFile).use { stream ->
                targetBitmap.compress(Bitmap.CompressFormat.JPEG, 74, stream)
                stream.flush()
            }
            if (tempFile.exists() && tempFile.length() > 0) {
                if (outFile.exists() && outFile.length() > 0) {
                    tempFile.delete()
                    return outFile.absolutePath
                }
                if (tempFile.renameTo(outFile)) {
                    return outFile.absolutePath
                }
            }
            tempFile.delete()
            return null
        } catch (_: Throwable) {
            tempFile.delete()
            return null
        } finally {
            scaled?.recycle()
            if (bitmap != null && bitmap !== scaled) {
                bitmap.recycle()
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    retriever.close()
                } else {
                    retriever.release()
                }
            } catch (_: Throwable) {
            }
        }
    }

    private fun decodeFastKeyframe(
        retriever: MediaMetadataRetriever,
        maxWidth: Int
    ): Bitmap? {
        val maxHeight = (maxWidth * 1.8f).roundToInt()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            // Hardware-downscaled first keyframe decode: minimal RAM & fastest seek.
            return retriever.getScaledFrameAtTime(
                0L,
                MediaMetadataRetriever.OPTION_CLOSEST_SYNC,
                maxWidth,
                maxHeight
            ) ?: retriever.getScaledFrameAtTime(
                500_000L,
                MediaMetadataRetriever.OPTION_CLOSEST_SYNC,
                maxWidth,
                maxHeight
            ) ?: retriever.getFrameAtTime(-1L)
        }
        return retriever.getFrameAtTime(
            0L,
            MediaMetadataRetriever.OPTION_CLOSEST_SYNC
        ) ?: retriever.getFrameAtTime(
            500_000L,
            MediaMetadataRetriever.OPTION_CLOSEST_SYNC
        ) ?: retriever.getFrameAtTime(-1L)
    }

    private fun openAppNotificationSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(intent)
                return true
            } catch (_: Throwable) {
                // Fall back to application details settings below.
            }
        }
        return try {
            val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", packageName, null)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(fallback)
            true
        } catch (_: Throwable) {
            false
        }
    }

    override fun onDestroy() {
        thumbExecutor.shutdownNow()
        super.onDestroy()
    }
}
