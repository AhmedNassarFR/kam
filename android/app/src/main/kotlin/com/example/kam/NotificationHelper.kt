package com.example.kam

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import androidx.core.app.NotificationCompat

object NotificationHelper {
    const val TRANSACTION_CHANNEL_ID = "kam_transaction_channel"
    const val SERVICE_CHANNEL_ID = "kam_sms_service_channel"

    fun createNotificationChannels(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                    ?: return

            // Service Channel (Low importance for persistent background service notification)
            val serviceChannel = NotificationChannel(
                SERVICE_CHANNEL_ID,
                "Background SMS Tracking",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Keeps KAM active in the background to monitor financial SMS"
                setShowBadge(false)
            }

            // Transaction Channel (High importance with heads-up banner, sound, vibration, and lockscreen visibility)
            val soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val audioAttributes = AudioAttributes.Builder()
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .build()

            val alertChannel = NotificationChannel(
                TRANSACTION_CHANNEL_ID,
                "Transaction Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Alerts for detected income and expenses"
                enableLights(true)
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 250, 200, 250)
                setSound(soundUri, audioAttributes)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                setShowBadge(true)
            }

            notificationManager.createNotificationChannel(serviceChannel)
            notificationManager.createNotificationChannel(alertChannel)
        }
    }

    fun showTransactionNotification(
        context: Context,
        amount: String,
        currency: String,
        isExpense: Boolean,
        details: String,
        language: String
    ) {
        createNotificationChannels(context)

        val isAr = language.startsWith("ar", ignoreCase = true)

        val formattedCurrency = if (isAr) {
            if (currency.equals("EGP", ignoreCase = true)) "ج.م" else currency
        } else {
            currency
        }

        val title = if (isAr) {
            if (isExpense) "💸 تم تسجيل مصروف جديد: $amount $formattedCurrency"
            else "💰 تم تسجيل إيداع جديد: $amount $formattedCurrency"
        } else {
            if (isExpense) "💸 New expense recorded: $amount $formattedCurrency"
            else "💰 New income recorded: $amount $formattedCurrency"
        }

        val body = if (details.isNotBlank()) {
            details
        } else {
            if (isAr) "تم رصد المعاملة وحفظها تلقائياً في كام"
            else "Transaction detected and recorded automatically in KAM"
        }

        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }

        val pendingIntent = PendingIntent.getActivity(
            context,
            (System.currentTimeMillis() % 100000).toInt(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(context, TRANSACTION_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION))
            .setVibrate(longArrayOf(0, 250, 200, 250))
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        val notificationManager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        notificationManager?.notify((System.currentTimeMillis() % 100000).toInt(), notification)
    }
}
