package com.example.kam

import android.app.Notification
import android.content.ComponentName
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log

/** Catches InstaPay transfers, which arrive as app notifications rather than SMS. */
class KamNotificationListener : NotificationListenerService() {
    private val instaPayWording = listOf(
        "instapay", "انستاباي", "إنستاباي", "استلام نقود", "إرسال نقود", "ارسال نقود",
    )

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        // Our own transaction alerts mention InstaPay too; reading them back would loop.
        if (sbn == null || sbn.packageName == packageName) return
        try {
            val extras = sbn.notification?.extras ?: return
            val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
            val body = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
                ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString().orEmpty()
            if (body.isEmpty()) return

            val fromInstaPay = sbn.packageName.contains("instapay", ignoreCase = true) ||
                instaPayWording.any { title.contains(it, ignoreCase = true) || body.contains(it, ignoreCase = true) }
            if (!fromInstaPay) return

            val text = if (title.isNotEmpty() && !body.startsWith(title)) "$title: $body" else body
            IncomingMessages.onPaymentNotification(applicationContext, "InstaPay", text, sbn.postTime)
        } catch (e: Exception) {
            Log.e("KamNotifListener", "Could not read notification", e)
        }
    }

    override fun onListenerDisconnected() {
        requestRebind(ComponentName(this, KamNotificationListener::class.java))
    }
}
