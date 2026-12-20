package com.goroadik.app

import android.content.Intent
import android.os.SystemClock
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

class IncomingMapShareBridge(messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "com.goroadik.app/map_sharing")
    private val pending = ArrayDeque<Map<String, String>>()
    private var preferredReference = ""
    private var preferredAt = 0L

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getPendingShare" -> result.success(pending.firstOrNull())
                "ackShare" -> {
                    val id = call.argument<String>("id")
                    pending.removeAll { it["id"] == id }
                    if (pending.isNotEmpty()) channel.invokeMethod("shareChanged", null)
                    result.success(null)
                }
                "preferChat" -> {
                    preferredReference = call.argument<String>("reference") ?: ""
                    preferredAt = SystemClock.elapsedRealtime()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun receive(intent: Intent?) {
        if (intent?.action != Intent.ACTION_SEND ||
            intent.type?.startsWith("text/") != true) return
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
            ?: intent.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.let {
                it.text?.toString() ?: it.uri?.toString()
            } ?: return
        if (text.isBlank()) return
        val data = mutableMapOf("id" to UUID.randomUUID().toString(),
            "text" to text.take(2001))
        if (preferredReference.isNotEmpty() &&
            SystemClock.elapsedRealtime() - preferredAt < 600_000L) {
            data["preferredReference"] = preferredReference
        }
        preferredReference = ""
        if (pending.size >= 8) pending.removeFirst()
        pending.addLast(data)
        channel.invokeMethod("shareChanged", null)
    }
}
