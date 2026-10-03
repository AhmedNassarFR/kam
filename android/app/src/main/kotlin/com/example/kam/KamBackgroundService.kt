package com.example.kam

import android.app.ActivityManager
import android.app.AlarmManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.database.ContentObserver
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import android.provider.Telephony
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

class KamBackgroundService : Service() {
    companion object {
        private const val TAG = "KamBgService"
        const val NOTIFICATION_ID = 1001
        const val ACTION_START = "ACTION_START_KAM_SERVICE"
        const val ACTION_STOP = "ACTION_STOP_KAM_SERVICE"

        var isRunning: Boolean = false
            private set

        fun isServiceRunning(context: Context): Boolean {
            if (isRunning) return true
            try {
                val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                manager?.let {
                    @Suppress("DEPRECATION")
                    for (service in it.getRunningServices(Int.MAX_VALUE)) {
                        if (KamBackgroundService::class.java.name == service.service.className) {
                            isRunning = true
                            return true
                        }
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error checking running services", e)
            }
            return isRunning
        }

        fun startService(context: Context) {
            try {
                val intent = Intent(context, KamBackgroundService::class.java).apply {
                    action = ACTION_START
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error starting service", e)
            }
        }

        fun stopService(context: Context) {
            try {
                val intent = Intent(context, KamBackgroundService::class.java).apply {
                    action = ACTION_STOP
                }
                context.stopService(intent)
            } catch (e: Exception) {
                Log.e(TAG, "Error stopping service", e)
            }
        }
    }

    private var smsReceiver: BroadcastReceiver? = null
    private var smsObserver: ContentObserver? = null
    private var lastCheckedSmsDate: Long = System.currentTimeMillis() - 60000

    override fun onCreate() {
        super.onCreate()
        NotificationHelper.createNotificationChannels(this)
        registerSmsListeners()
    }

    private fun registerSmsListeners() {
        // 1. Dynamic SMS BroadcastReceiver while service is alive
        try {
            if (smsReceiver == null) {
                smsReceiver = object : BroadcastReceiver() {
                    override fun onReceive(context: Context, intent: Intent) {
                        SmsReceiver().onReceive(context, intent)
                    }
                }
                val filter = IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION).apply {
                    priority = 999
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    registerReceiver(smsReceiver, filter, ContextCompat.RECEIVER_EXPORTED)
                } else {
                    registerReceiver(smsReceiver, filter)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error registering dynamic SMS receiver", e)
        }

        // 2. ContentObserver on SMS Inbox to catch messages even if broadcast was throttled
        try {
            if (smsObserver == null) {
                smsObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
                    override fun onChange(selfChange: Boolean, uri: Uri?) {
                        super.onChange(selfChange, uri)
                        checkLatestInboxSms()
                    }
                }
                contentResolver.registerContentObserver(
                    Telephony.Sms.Inbox.CONTENT_URI,
                    true,
                    smsObserver!!
                )
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error registering SMS content observer", e)
        }
    }

    private fun checkLatestInboxSms() {
        try {
            val projection = arrayOf(
                Telephony.Sms._ID,
                Telephony.Sms.ADDRESS,
                Telephony.Sms.BODY,
                Telephony.Sms.DATE
            )
            val selection = "${Telephony.Sms.DATE} > ?"
            val selectionArgs = arrayOf(lastCheckedSmsDate.toString())
            val sortOrder = "${Telephony.Sms.DATE} DESC LIMIT 5"

            val cursor = contentResolver.query(
                Telephony.Sms.Inbox.CONTENT_URI,
                projection,
                selection,
                selectionArgs,
                sortOrder
            )

            cursor?.use {
                val addressIdx = it.getColumnIndex(Telephony.Sms.ADDRESS)
                val bodyIdx = it.getColumnIndex(Telephony.Sms.BODY)
                val dateIdx = it.getColumnIndex(Telephony.Sms.DATE)

                while (it.moveToNext()) {
                    val address = if (addressIdx != -1) it.getString(addressIdx) ?: "" else ""
                    val body = if (bodyIdx != -1) it.getString(bodyIdx) ?: "" else ""
                    val date = if (dateIdx != -1) it.getLong(dateIdx) else System.currentTimeMillis()

                    if (date > lastCheckedSmsDate) {
                        lastCheckedSmsDate = date
                    }

                    SmsReceiver.processIncomingMessage(applicationContext, address, body, date)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error reading inbox SMS in observer", e)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            isRunning = false
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    stopForeground(STOP_FOREGROUND_REMOVE)
                } else {
                    @Suppress("DEPRECATION")
                    stopForeground(true)
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error in stopForeground", e)
            }
            stopSelf()
            return START_NOT_STICKY
        }

        isRunning = true

        NotificationHelper.createNotificationChannels(this)

        val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val lang = prefs.getString("flutter.pref_app_language", "ar") ?: "ar"
        val isAr = lang.startsWith("ar", ignoreCase = true)

        val title = if (isAr) "كام — المتابعة التلقائية قيد التشغيل" else "KAM — Auto-tracking is running"
        val content = if (isAr) {
            "يراقب الرسائل المصرفية الواردة لتسجيل النفقات تلقائياً"
        } else {
            "Monitoring bank messages to record transactions automatically"
        }

        val openIntent = Intent(this, MainActivity::class.java).apply {
            this.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }

        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(this, NotificationHelper.SERVICE_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(content)
            .setOngoing(true)
            .setContentIntent(pendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .build()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                ServiceCompat.startForeground(
                    this,
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: Throwable) {
            Log.e(TAG, "startForeground with dataSync failed, trying fallback", e)
            try {
                startForeground(NOTIFICATION_ID, notification)
            } catch (e2: Throwable) {
                Log.e(TAG, "Fallback startForeground also failed", e2)
            }
        }

        return START_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        // Keep service alive if enabled
        val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val isServiceEnabled = prefs.getBoolean("flutter.pref_background_service_enabled", true)
        val isSmsEnabled = prefs.getBoolean("flutter.pref_sms_enabled", true)
        if (isServiceEnabled && isSmsEnabled) {
            try {
                val restartIntent = Intent(applicationContext, KamBackgroundService::class.java).apply {
                    action = ACTION_START
                }
                val restartPendingIntent = PendingIntent.getService(
                    applicationContext,
                    1002,
                    restartIntent,
                    PendingIntent.FLAG_ONE_SHOT or PendingIntent.FLAG_IMMUTABLE
                )
                val alarmManager = getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                alarmManager?.set(
                    AlarmManager.ELAPSED_REALTIME_WAKEUP,
                    SystemClock.elapsedRealtime() + 1500,
                    restartPendingIntent
                )
            } catch (e: Exception) {
                Log.e(TAG, "Error setting restart alarm", e)
            }
        }
    }

    override fun onDestroy() {
        isRunning = false
        try {
            smsReceiver?.let { unregisterReceiver(it) }
            smsReceiver = null
        } catch (_: Exception) {}

        try {
            smsObserver?.let { contentResolver.unregisterContentObserver(it) }
            smsObserver = null
        } catch (_: Exception) {}

        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
