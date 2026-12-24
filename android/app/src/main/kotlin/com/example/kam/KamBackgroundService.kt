package com.example.kam

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.database.ContentObserver
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.SystemClock
import android.provider.Telephony
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat

/**
 * Keeps the process alive and watches the SMS inbox, for phones that hold back the
 * SMS broadcast from apps they consider idle. The manifest receiver still does the
 * main work; this is the second line.
 *
 * Runs as a special-use foreground service: data-sync services are stopped by the
 * system after six hours and cannot be started at boot on Android 15.
 */
class KamBackgroundService : Service() {
    companion object {
        private const val TAG = "KamBgService"
        private const val NOTIFICATION_ID = 1001
        private const val RESTART_REQUEST = 1002
        private const val RESTART_DELAY_MS = 2_000L

        @Volatile
        var isRunning = false
            private set

        fun start(context: Context) {
            try {
                ContextCompat.startForegroundService(context, Intent(context, KamBackgroundService::class.java))
            } catch (e: Exception) {
                // Refused when the app is in the background without a battery exemption.
                Log.w(TAG, "Start refused: ${e.message}")
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, KamBackgroundService::class.java))
        }

        fun startIfEnabled(context: Context) {
            if (!isRunning && KamSettings.read(context).tracksInBackground) start(context)
        }
    }

    private var inboxThread: HandlerThread? = null
    private var inboxObserver: ContentObserver? = null
    private var lastSeenDate = System.currentTimeMillis()

    override fun onCreate() {
        super.onCreate()
        val thread = HandlerThread("kam-inbox").also { it.start() }
        val observer = object : ContentObserver(Handler(thread.looper)) {
            override fun onChange(selfChange: Boolean, uri: Uri?) = readNewInboxMessages()
        }
        try {
            contentResolver.registerContentObserver(Telephony.Sms.CONTENT_URI, true, observer)
            inboxObserver = observer
        } catch (e: Exception) {
            Log.w(TAG, "Inbox observer unavailable: ${e.message}")
        }
        inboxThread = thread
    }

    private fun readNewInboxMessages() {
        try {
            contentResolver.query(
                Telephony.Sms.Inbox.CONTENT_URI,
                arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
                "${Telephony.Sms.DATE} > ?",
                arrayOf(lastSeenDate.toString()),
                "${Telephony.Sms.DATE} ASC",
            )?.use { cursor ->
                while (cursor.moveToNext()) {
                    val date = cursor.getLong(2)
                    lastSeenDate = maxOf(lastSeenDate, date)
                    IncomingMessages.onSms(
                        applicationContext,
                        cursor.getString(0).orEmpty(),
                        cursor.getString(1).orEmpty(),
                        date,
                    )
                }
            }
        } catch (e: Exception) {
            Log.w(TAG, "Could not read inbox: ${e.message}")
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        TransactionNotifier.createChannels(this)
        val arabic = KamSettings.read(this).isArabic
        val notification = NotificationCompat.Builder(this, TransactionNotifier.SERVICE_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kam)
            .setContentTitle(if (arabic) "كام يتابع رسائل البنك" else "Kam is watching for bank messages")
            .setOngoing(true)
            .setShowWhen(false)
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setContentIntent(
                PendingIntent.getActivity(
                    this,
                    0,
                    Intent(this, MainActivity::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
            )
            .build()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            isRunning = true
        } catch (e: Exception) {
            Log.e(TAG, "Could not enter the foreground", e)
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    // Some phones kill the process when the app is swiped away or the service is
    // stopped for them; an alarm brings it back.
    override fun onTaskRemoved(rootIntent: Intent?) {
        scheduleRestart()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        isRunning = false
        inboxObserver?.let(contentResolver::unregisterContentObserver)
        inboxThread?.quitSafely()
        scheduleRestart()
        super.onDestroy()
    }

    private fun scheduleRestart() {
        if (!KamSettings.read(this).tracksInBackground) return
        val intent = Intent(applicationContext, KamBackgroundService::class.java)
        val flags = PendingIntent.FLAG_ONE_SHOT or PendingIntent.FLAG_IMMUTABLE
        val restart = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            PendingIntent.getForegroundService(applicationContext, RESTART_REQUEST, intent, flags)
        } else {
            PendingIntent.getService(applicationContext, RESTART_REQUEST, intent, flags)
        }
        getSystemService(AlarmManager::class.java)?.setAndAllowWhileIdle(
            AlarmManager.ELAPSED_REALTIME_WAKEUP,
            SystemClock.elapsedRealtime() + RESTART_DELAY_MS,
            restart,
        )
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
