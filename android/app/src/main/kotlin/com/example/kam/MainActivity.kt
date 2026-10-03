package com.example.kam

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.provider.Telephony
import android.util.Log
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val TAG = "KamMainActivity"
        private const val CHANNEL = "kam/sms_channel"
        private var methodChannel: MethodChannel? = null
        var isForeground: Boolean = false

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

    override fun onResume() {
        super.onResume()
        isForeground = true
    }

    override fun onPause() {
        super.onPause()
        isForeground = false
    }

    override fun onDestroy() {
        isForeground = false
        methodChannel = null
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
            when (call.method) {
                "getPendingSms", "getPendingBackgroundSms" -> {
                    try {
                        val pending = SmsReceiver.getPendingSms(applicationContext)
                        SmsReceiver.clearPendingSms(applicationContext)
                        result.success(pending)
                    } catch (e: Exception) {
                        result.error("PENDING_SMS_ERROR", e.message, null)
                    }
                }
                "clearPendingBackgroundSms" -> {
                    try {
                        SmsReceiver.clearPendingSms(applicationContext)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("CLEAR_PENDING_ERROR", e.message, null)
                    }
                }
                "readBankSms" -> {
                    val senders = call.argument<List<String>>("senders") ?: emptyList()
                    val limit = call.argument<Int>("limit") ?: 100
                    val sinceTimestamp = call.argument<Long>("sinceTimestamp") ?: 0L
                    try {
                        val messages = readSmsMessages(senders, limit, sinceTimestamp)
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
                "startBackgroundService" -> {
                    try {
                        KamBackgroundService.startService(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("START_SERVICE_ERROR", e.message, null)
                    }
                }
                "stopBackgroundService" -> {
                    try {
                        KamBackgroundService.stopService(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("STOP_SERVICE_ERROR", e.message, null)
                    }
                }
                "isBackgroundServiceRunning" -> {
                    result.success(KamBackgroundService.isServiceRunning(this))
                }
                "showTransactionNotification" -> {
                    try {
                        val amount = call.argument<String>("amount") ?: ""
                        val currency = call.argument<String>("currency") ?: "EGP"
                        val isExpense = call.argument<Boolean>("isExpense") ?: true
                        val details = call.argument<String>("details") ?: ""
                        val language = call.argument<String>("language") ?: "ar"

                        NotificationHelper.showTransactionNotification(
                            context = this,
                            amount = amount,
                            currency = currency,
                            isExpense = isExpense,
                            details = details,
                            language = language
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("NOTIFICATION_ERROR", e.message, null)
                    }
                }
                "syncSettingsToNative" -> {
                    try {
                        val enabled = call.argument<Boolean>("smsEnabled") ?: false
                        val senders = call.argument<List<String>>("senders") ?: emptyList()
                        val language = call.argument<String>("language") ?: "ar"
                        val currency = call.argument<String>("currency") ?: "EGP"
                        val bgServiceEnabled = call.argument<Boolean>("bgServiceEnabled") ?: true

                        val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                        prefs.edit()
                            .putBoolean("flutter.pref_sms_enabled", enabled)
                            .putBoolean("flutter.pref_background_service_enabled", bgServiceEnabled)
                            .putString("flutter.pref_sms_senders_raw", JSONArray(senders).toString())
                            .putString("flutter.pref_app_language", language)
                            .putString("flutter.pref_app_currency", currency)
                            .apply()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SYNC_SETTINGS_ERROR", e.message, null)
                    }
                }
                "isNotificationListenerGranted" -> {
                    val enabledPackages = NotificationManagerCompat.getEnabledListenerPackages(this)
                    result.success(enabledPackages.contains(packageName))
                }
                "requestNotificationListenerPermission" -> {
                    try {
                        val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SETTINGS_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun readSmsMessages(
        targetSenders: List<String>,
        limit: Int,
        sinceTimestamp: Long = 0L
    ): List<Map<String, Any>> {
        val list = mutableListOf<Map<String, Any>>()
        val resolver: ContentResolver = contentResolver
        val uri = Telephony.Sms.Inbox.CONTENT_URI
        val projection = arrayOf(
            Telephony.Sms._ID,
            Telephony.Sms.ADDRESS,
            Telephony.Sms.BODY,
            Telephony.Sms.DATE
        )

        val selection = if (sinceTimestamp > 0) "${Telephony.Sms.DATE} > ?" else null
        val selectionArgs = if (sinceTimestamp > 0) arrayOf(sinceTimestamp.toString()) else null
        val sortOrder = "${Telephony.Sms.DATE} DESC LIMIT $limit"

        val cursor: Cursor? = resolver.query(uri, projection, selection, selectionArgs, sortOrder)
        cursor?.use {
            val addressIdx = it.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIdx = it.getColumnIndex(Telephony.Sms.BODY)
            val dateIdx = it.getColumnIndex(Telephony.Sms.DATE)

            val lowerTargets = targetSenders
                .map { s -> s.trim().lowercase() }
                .filter { s -> s.isNotEmpty() }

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
