package com.example.kam

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.provider.Telephony
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "kam/sms_channel"
        private var channel: MethodChannel? = null

        @Volatile
        var isForeground = false
            private set

        /** Tells Flutter the queue has something new while the app is on screen. */
        fun announcePending() {
            Handler(Looper.getMainLooper()).post { channel?.invokeMethod("onPendingSms", null) }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        useHighestRefreshRate()
    }

    // Without this, phones with 90/120 Hz panels run Flutter at 60.
    private fun useHighestRefreshRate() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        @Suppress("DEPRECATION")
        val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) display else windowManager.defaultDisplay
        val current = display?.mode ?: return
        val fastest = display.supportedModes
            .filter { it.physicalWidth == current.physicalWidth && it.physicalHeight == current.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = fastest.modeId }
    }

    override fun onResume() {
        super.onResume()
        isForeground = true
    }

    override fun onPause() {
        isForeground = false
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(::onMethodCall)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getPendingSms" -> result.success(IncomingMessages.pending(applicationContext))
                "ackPendingSms" -> {
                    IncomingMessages.acknowledge(applicationContext, call.argument<Int>("count") ?: 0)
                    result.success(null)
                }
                "readBankSms" -> result.success(
                    readInbox(
                        senders = call.argument<List<String>>("senders").orEmpty(),
                        limit = call.argument<Int>("limit") ?: 100,
                        since = call.argument<Number>("sinceTimestamp")?.toLong() ?: 0L,
                    )
                )
                "getRecentSmsSenders" -> result.success(recentSenders(limit = 100))
                "startBackgroundService" -> {
                    KamBackgroundService.start(this)
                    result.success(null)
                }
                "stopBackgroundService" -> {
                    KamBackgroundService.stop(this)
                    result.success(null)
                }
                "isBackgroundServiceRunning" -> result.success(KamBackgroundService.isRunning)
                "showTransactionNotification" -> {
                    TransactionNotifier.show(
                        context = this,
                        amount = call.argument<Number>("amount")?.toDouble() ?: 0.0,
                        isExpense = call.argument<Boolean>("isExpense") ?: true,
                        details = call.argument<String>("details").orEmpty(),
                        settings = KamSettings.read(this),
                    )
                    result.success(null)
                }
                "syncSettingsToNative" -> {
                    saveSettings(call)
                    result.success(null)
                }
                "isNotificationListenerGranted" -> result.success(
                    NotificationManagerCompat.getEnabledListenerPackages(this).contains(packageName)
                )
                "requestNotificationListenerPermission" -> {
                    startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    result.success(null)
                }
                "isIgnoringBatteryOptimizations" -> result.success(
                    getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)
                )
                "requestIgnoreBatteryOptimizations" -> {
                    requestBatteryExemption()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("KAM_NATIVE", e.message, null)
        }
    }

    private fun saveSettings(call: MethodCall) {
        val examples = JSONArray()
        for (example in call.argument<List<Map<String, Any>>>("examples").orEmpty()) {
            examples.put(JSONObject(example))
        }
        getSharedPreferences(KamSettings.PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean(KamSettings.KEY_SMS_ENABLED, call.argument<Boolean>("smsEnabled") ?: false)
            .putBoolean(KamSettings.KEY_SERVICE_ENABLED, call.argument<Boolean>("bgServiceEnabled") ?: true)
            .putString(KamSettings.KEY_SENDERS, JSONArray(call.argument<List<String>>("senders").orEmpty()).toString())
            .putString(KamSettings.KEY_EXAMPLES, examples.toString())
            .putString(KamSettings.KEY_LANGUAGE, call.argument<String>("language") ?: "ar")
            .putString(KamSettings.KEY_CURRENCY, call.argument<String>("currency") ?: "EGP")
            .apply()
    }

    private fun requestBatteryExemption() {
        try {
            startActivity(
                Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName"))
            )
        } catch (_: Exception) {
            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
        }
    }

    private fun readInbox(senders: List<String>, limit: Int, since: Long): List<Map<String, Any>> {
        val wanted = senders.map { it.trim().lowercase() }.filter { it.isNotEmpty() }
        val messages = mutableListOf<Map<String, Any>>()
        contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
            if (since > 0) "${Telephony.Sms.DATE} > ?" else null,
            if (since > 0) arrayOf(since.toString()) else null,
            "${Telephony.Sms.DATE} DESC",
        )?.use { cursor ->
            // The limit counts matching messages, so a busy inbox does not hide bank ones.
            while (cursor.moveToNext() && messages.size < limit) {
                val address = cursor.getString(0).orEmpty()
                val from = address.lowercase()
                if (wanted.isEmpty() || wanted.any(from::contains)) {
                    messages.add(
                        mapOf("sender" to address, "body" to cursor.getString(1).orEmpty(), "date" to cursor.getLong(2))
                    )
                }
            }
        }
        return messages
    }

    private fun recentSenders(limit: Int): List<String> {
        val senders = linkedSetOf<String>()
        contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms.ADDRESS),
            null,
            null,
            "${Telephony.Sms.DATE} DESC",
        )?.use { cursor ->
            while (cursor.moveToNext() && senders.size < limit) {
                cursor.getString(0)?.trim()?.takeIf { it.isNotEmpty() }?.let(senders::add)
            }
        }
        return senders.toList()
    }
}
