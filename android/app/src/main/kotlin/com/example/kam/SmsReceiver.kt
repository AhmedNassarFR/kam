package com.example.kam

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject

class SmsReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "KamSmsReceiver"
        const val PREFS_NAME = "kam_pending_sms"
        const val KEY_PENDING_SMS = "pending_sms_list"

        fun getPendingSms(context: Context): List<Map<String, Any>> {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val jsonStr = prefs.getString(KEY_PENDING_SMS, null) ?: return emptyList()
            val list = mutableListOf<Map<String, Any>>()
            try {
                val array = JSONArray(jsonStr)
                for (i in 0 until array.length()) {
                    val obj = array.getJSONObject(i)
                    list.add(
                        mapOf(
                            "sender" to obj.optString("sender", ""),
                            "body" to obj.optString("body", ""),
                            "date" to obj.optLong("date", System.currentTimeMillis())
                        )
                    )
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error parsing pending SMS", e)
            }
            return list
        }

        fun clearPendingSms(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().remove(KEY_PENDING_SMS).apply()
        }

        fun savePendingSms(context: Context, sender: String, body: String, timestamp: Long) {
            try {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val existingStr = prefs.getString(KEY_PENDING_SMS, "[]")
                val array = JSONArray(existingStr)
                val obj = JSONObject().apply {
                    put("sender", sender)
                    put("body", body)
                    put("date", timestamp)
                }
                array.put(obj)
                prefs.edit().putString(KEY_PENDING_SMS, array.toString()).apply()
            } catch (e: Exception) {
                Log.e(TAG, "Error saving pending SMS", e)
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return

        try {
            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
            if (messages.isNullOrEmpty()) return

            val sender = messages[0].displayOriginatingAddress ?: ""
            val timestamp = messages[0].timestampMillis

            val bodyBuilder = StringBuilder()
            for (msg in messages) {
                bodyBuilder.append(msg.displayMessageBody ?: "")
            }
            val body = bodyBuilder.toString()

            // 1. If MainActivity is alive and attached, send it to Flutter in real-time
            val delivered = MainActivity.onSmsReceived(sender, body, timestamp)

            // 2. If app is in background or killed (not delivered immediately),
            // save to pending SharedPreferences so it's safely processed when app opens/resumes
            // without needing risky Foreground Services that crash on Android 12+/14+
            if (!delivered) {
                savePendingSms(context, sender, body, timestamp)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error in SmsReceiver onReceive", e)
        }
    }
}
