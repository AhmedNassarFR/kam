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
        const val PREFS_NAME = "FlutterSharedPreferences"
        const val KEY_PENDING_SMS = "kam_pending_background_sms"

        val DEFAULT_BANK_SENDERS = listOf(
            "19623", "19888", "16607", "19700", "19555", "19988", "19033", "19322", "19666",
            "cib", "nbe", "qnb", "banquemisr", "bm", "vodafonecash", "orangecash", "etisalatcash",
            "wepay", "instapay", "alrajhi", "snb", "alinma", "emiratesnbd", "adcb", "fawry"
        )

        fun getPendingSms(context: Context): List<Map<String, Any>> {
            val list = mutableListOf<Map<String, Any>>()
            try {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val jsonStr = prefs.getString(KEY_PENDING_SMS, null)
                if (!jsonStr.isNullOrEmpty()) {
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
                }

                // Also check fallback prefs if any
                val legacyPrefs = context.getSharedPreferences("kam_pending_sms", Context.MODE_PRIVATE)
                val legacyStr = legacyPrefs.getString("pending_sms_list", null)
                if (!legacyStr.isNullOrEmpty()) {
                    val array = JSONArray(legacyStr)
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
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error parsing pending SMS", e)
            }
            return list
        }

        fun clearPendingSms(context: Context) {
            try {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                prefs.edit().remove(KEY_PENDING_SMS).apply()
                val legacyPrefs = context.getSharedPreferences("kam_pending_sms", Context.MODE_PRIVATE)
                legacyPrefs.edit().remove("pending_sms_list").apply()
            } catch (e: Exception) {
                Log.e(TAG, "Error clearing pending SMS", e)
            }
        }

        fun savePendingSms(context: Context, sender: String, body: String, timestamp: Long) {
            try {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val existingStr = prefs.getString(KEY_PENDING_SMS, "[]") ?: "[]"
                val array = try {
                    JSONArray(existingStr)
                } catch (_: Exception) {
                    JSONArray()
                }

                // Prevent immediate duplicate entries in pending queue within 15 seconds
                for (i in 0 until array.length()) {
                    val obj = array.getJSONObject(i)
                    if (obj.optString("sender") == sender &&
                        obj.optString("body") == body &&
                        Math.abs(obj.optLong("date") - timestamp) < 15000
                    ) {
                        return
                    }
                }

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

        fun processIncomingMessage(context: Context, sender: String, body: String, timestamp: Long) {
            try {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val smsEnabled = prefs.getBoolean("flutter.pref_sms_enabled", true)
                if (!smsEnabled) return

                val lowerSender = sender.trim().lowercase()
                val sendersRaw = prefs.getString("flutter.pref_sms_senders_raw", null)
                val sendersList = if (!sendersRaw.isNullOrEmpty()) {
                    try {
                        val array = JSONArray(sendersRaw)
                        (0 until array.length()).map { array.getString(it).trim().lowercase() }
                    } catch (_: Exception) {
                        DEFAULT_BANK_SENDERS
                    }
                } else {
                    DEFAULT_BANK_SENDERS
                }

                val lowerBody = body.lowercase()
                val hasStrongBankKeywords = lowerBody.contains("تم خصم") ||
                        lowerBody.contains("تم إضافة") ||
                        lowerBody.contains("تم اضافة") ||
                        lowerBody.contains("تحويل لحظي") ||
                        lowerBody.contains("بطاقة الخصم") ||
                        lowerBody.contains("الرصيد المتاح") ||
                        lowerBody.contains("رقم مرجعي") ||
                        lowerBody.contains("debit card") ||
                        lowerBody.contains("credit card") ||
                        lowerBody.contains("ipn transfer") ||
                        lowerBody.contains("instapay") ||
                        lowerBody.contains("@instapay")

                val isBankSender = hasStrongBankKeywords || sendersList.any { target ->
                    target.isNotEmpty() && (lowerSender.contains(target) || target.contains(lowerSender))
                }

                if (!isBankSender) return

                // 1. If MainActivity is alive and attached, send it to Flutter in real-time
                var delivered = false
                if (MainActivity.isForeground) {
                    delivered = MainActivity.onSmsReceived(sender, body, timestamp)
                }

                // 2. If app is in background or killed (not delivered in foreground),
                // save to pending SharedPreferences and display rich notification immediately
                if (!delivered) {
                    savePendingSms(context, sender, body, timestamp)

                    try {
                        val parsed = SmsQuickParser.quickParse(body, sender)
                        val language = prefs.getString("flutter.pref_app_language", "ar") ?: "ar"
                        val currency = prefs.getString("flutter.pref_app_currency", "EGP") ?: "EGP"
                        val isAr = language.startsWith("ar", ignoreCase = true)
                        val details = if (isAr) {
                            "$sender • ${if (parsed.isExpense) "خصم / مدفوعات" else "إيداع / استلام"}"
                        } else {
                            "$sender • ${if (parsed.isExpense) "Expense / Debit" else "Income / Deposit"}"
                        }

                        NotificationHelper.showTransactionNotification(
                            context = context,
                            amount = parsed.amount,
                            currency = currency,
                            isExpense = parsed.isExpense,
                            details = details,
                            language = language
                        )
                    } catch (ne: Exception) {
                        Log.e(TAG, "Error displaying SMS notification", ne)
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error in processIncomingMessage", e)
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
                val part = msg.displayMessageBody
                if (!part.isNullOrEmpty()) {
                    bodyBuilder.append(part)
                }
            }
            val body = bodyBuilder.toString()

            processIncomingMessage(context, sender, body, timestamp)
        } catch (e: Exception) {
            Log.e(TAG, "Error in SmsReceiver onReceive", e)
        }
    }
}
