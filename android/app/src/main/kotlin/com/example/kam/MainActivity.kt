package com.example.kam

import android.content.ContentResolver
import android.database.Cursor
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "KamMainActivity"
        private const val CHANNEL = "kam/sms_channel"
        private var methodChannel: MethodChannel? = null

        fun onSmsReceived(sender: String, body: String, timestamp: Long): Boolean {
            val channel = methodChannel ?: return false
            Handler(Looper.getMainLooper()).post {
                try {
                    val data = mapOf(
                        "sender" to sender,
                        "body" to body,
                        "date" to timestamp
                    )
                    channel.invokeMethod("onSmsReceived", data)
                } catch (e: Exception) {
                    Log.e(TAG, "Error invoking onSmsReceived on MethodChannel", e)
                }
            }
            return true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            when (call.method) {
                "getPendingSms" -> {
                    try {
                        val pending = SmsReceiver.getPendingSms(applicationContext)
                        SmsReceiver.clearPendingSms(applicationContext)
                        result.success(pending)
                    } catch (e: Exception) {
                        result.error("PENDING_SMS_ERROR", e.message, null)
                    }
                }
                "readBankSms" -> {
                    val senders = call.argument<List<String>>("senders") ?: emptyList()
                    val limit = call.argument<Int>("limit") ?: 100
                    try {
                        val messages = readSmsMessages(senders, limit)
                        result.success(messages)
                    } catch (e: Exception) {
                        result.error("READ_SMS_ERROR", e.message, null)
                    }
                }
                "getRecentSmsSenders" -> {
                    try {
                        val senders = getDistinctSenders(limit = 100)
                        result.success(senders)
                    } catch (e: Exception) {
                        result.error("QUERY_SENDERS_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun readSmsMessages(targetSenders: List<String>, limit: Int): List<Map<String, Any>> {
        val list = mutableListOf<Map<String, Any>>()
        val resolver: ContentResolver = contentResolver
        val uri = Telephony.Sms.Inbox.CONTENT_URI
        val projection = arrayOf(
            Telephony.Sms._ID,
            Telephony.Sms.ADDRESS,
            Telephony.Sms.BODY,
            Telephony.Sms.DATE
        )
        val sortOrder = "${Telephony.Sms.DATE} DESC LIMIT $limit"

        val cursor: Cursor? = resolver.query(uri, projection, null, null, sortOrder)
        cursor?.use {
            val addressIdx = it.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIdx = it.getColumnIndex(Telephony.Sms.BODY)
            val dateIdx = it.getColumnIndex(Telephony.Sms.DATE)

            val lowerTargets = targetSenders.map { s -> s.trim().lowercase() }.filter { s -> s.isNotEmpty() }

            while (it.moveToNext()) {
                val address = if (addressIdx != -1) it.getString(addressIdx) ?: "" else ""
                val body = if (bodyIdx != -1) it.getString(bodyIdx) ?: "" else ""
                val date = if (dateIdx != -1) it.getLong(dateIdx) else System.currentTimeMillis()

                val lowerAddr = address.lowercase()
                val matches = if (lowerTargets.isEmpty()) {
                    true
                } else {
                    lowerTargets.any { target -> lowerAddr.contains(target) }
                }

                if (matches) {
                    list.add(
                        mapOf(
                            "sender" to address,
                            "body" to body,
                            "date" to date
                        )
                    )
                }
            }
        }
        return list
    }

    private fun getDistinctSenders(limit: Int): List<String> {
        val senders = linkedSetOf<String>()
        val resolver: ContentResolver = contentResolver
        val uri = Telephony.Sms.Inbox.CONTENT_URI
        val projection = arrayOf(Telephony.Sms.ADDRESS)
        val sortOrder = "${Telephony.Sms.DATE} DESC LIMIT $limit"

        val cursor: Cursor? = resolver.query(uri, projection, null, null, sortOrder)
        cursor?.use {
            val addressIdx = it.getColumnIndex(Telephony.Sms.ADDRESS)
            while (it.moveToNext()) {
                if (addressIdx != -1) {
                    val addr = it.getString(addressIdx)
                    if (!addr.isNullOrBlank()) {
                        senders.add(addr.trim())
                    }
                }
            }
        }
        return senders.toList()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        methodChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
