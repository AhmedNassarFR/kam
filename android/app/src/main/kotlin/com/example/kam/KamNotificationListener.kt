package com.example.kam

import android.app.Notification
import android.content.Context
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log

class KamNotificationListener : NotificationListenerService() {
    companion object {
        private const val TAG = "KamNotifListener"
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        if (sbn == null) return

        try {
            val pkg = sbn.packageName ?: ""
            val extras = sbn.notification?.extras ?: return

            val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString() ?: ""
            val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString() ?: ""
            val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString() ?: ""
            val body = if (bigText.isNotEmpty()) bigText else text

            if (body.isEmpty()) return

            // Check if from InstaPay app or payment push notification (supports استلام نقود and إرسال نقود)
            val isInstaPay = pkg.contains("instapay", ignoreCase = true) ||
                    title.contains("InstaPay", ignoreCase = true) ||
                    title.contains("استلام نقود") ||
                    title.contains("إرسال نقود") ||
                    title.contains("ارسال نقود") ||
                    body.contains("@instapay", ignoreCase = true) ||
                    body.contains("InstaPay", ignoreCase = true) ||
                    body.contains("انستاباي", ignoreCase = true) ||
                    body.contains("إنستاباي", ignoreCase = true) ||
                    body.contains("استلام نقود") ||
                    body.contains("إرسال نقود") ||
                    body.contains("ارسال نقود")

            if (!isInstaPay) return

            val timestamp = sbn.postTime
            val sender = "InstaPay"
            val fullBody = if (title.isNotEmpty() && !body.startsWith(title)) "$title: $body" else body

            // 1. If MainActivity is open in foreground, deliver immediately in real time
            var delivered = false
            if (MainActivity.isForeground) {
                delivered = MainActivity.onSmsReceived(sender, fullBody, timestamp)
            }

            // 2. If app is in background or closed, save to pending queue and show heads-up alert
            if (!delivered) {
                SmsReceiver.savePendingSms(this, sender, fullBody, timestamp)

                try {
                    val parsed = SmsQuickParser.quickParse(fullBody, sender)
                    val prefs = getSharedPreferences(SmsReceiver.PREFS_NAME, Context.MODE_PRIVATE)
                    val language = prefs.getString("flutter.pref_app_language", "ar") ?: "ar"
                    val currency = prefs.getString("flutter.pref_app_currency", "EGP") ?: "EGP"

                    NotificationHelper.showTransactionNotification(
                        context = this,
                        amount = parsed.amount,
                        currency = currency,
                        isExpense = parsed.isExpense,
                        details = "$sender • ${parsed.description}",
                        language = language
                    )
                } catch (e: Exception) {
                    Log.e(TAG, "Error displaying notification for InstaPay", e)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error in KamNotificationListener onNotificationPosted", e)
        }
    }
}
