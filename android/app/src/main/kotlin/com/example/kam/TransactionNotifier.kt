package com.example.kam

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import java.text.DecimalFormat
import java.text.DecimalFormatSymbols
import java.util.Locale

object TransactionNotifier {
    const val SERVICE_CHANNEL = "kam_sms_service_channel"
    private const val ALERT_CHANNEL = "kam_transaction_channel"
    private const val GROUP = "kam_transactions"
    private const val SUMMARY_ID = 2000
    private const val SPENT = 0xFFE5484D.toInt()
    private const val RECEIVED = 0xFF0E9F6E.toInt()

    private val amountFormat = DecimalFormat("#,##0.##", DecimalFormatSymbols(Locale.US))

    fun createChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        val arabic = KamSettings.read(context).isArabic

        manager.createNotificationChannel(
            NotificationChannel(
                SERVICE_CHANNEL,
                if (arabic) "المتابعة في الخلفية" else "Background tracking",
                NotificationManager.IMPORTANCE_MIN,
            ).apply { setShowBadge(false) }
        )
        manager.createNotificationChannel(
            NotificationChannel(
                ALERT_CHANNEL,
                if (arabic) "المعاملات" else "Transactions",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 40, 60, 40)
                lockscreenVisibility = Notification.VISIBILITY_PRIVATE
            }
        )
    }

    /**
     * Heads-up alert: the amount with its sign as the title, where it came from under it,
     * tinted red for money out and green for money in.
     */
    fun show(
        context: Context,
        amount: Double,
        isExpense: Boolean,
        details: String,
        settings: KamSettings,
        timestamp: Long = System.currentTimeMillis(),
    ) {
        createChannels(context)
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        val arabic = settings.isArabic

        val currency = if (arabic && settings.currency.equals("EGP", ignoreCase = true)) "ج.م" else settings.currency
        val figure = "${if (isExpense) "−" else "+"}${amountFormat.format(amount)} $currency"
        val label = when {
            arabic && isExpense -> "مصروف"
            arabic -> "دخل"
            isExpense -> "Spent"
            else -> "Received"
        }
        val color = if (isExpense) SPENT else RECEIVED
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        fun base() = NotificationCompat.Builder(context, ALERT_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kam)
            .setColor(color)
            .setGroup(GROUP)
            .setAutoCancel(true)
            .setContentIntent(open)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)

        val alert = base()
            .setContentTitle(figure)
            .setContentText(details)
            .setSubText(label)
            .setStyle(NotificationCompat.BigTextStyle().bigText(details))
            .setWhen(timestamp)
            .setShowWhen(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .build()

        manager.notify((timestamp % Int.MAX_VALUE).toInt(), alert)
        // Several transactions collapse under one row instead of filling the shade.
        manager.notify(
            SUMMARY_ID,
            base()
                .setGroupSummary(true)
                .setGroupAlertBehavior(NotificationCompat.GROUP_ALERT_CHILDREN)
                .setStyle(NotificationCompat.InboxStyle())
                .build(),
        )
    }
}
