package com.example.kam

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            action == "android.intent.action.QUICKBOOT_POWERON"
        ) {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val isEnabled = prefs.getBoolean("flutter.pref_sms_enabled", false)
            val isBackgroundServiceEnabled = prefs.getBoolean("flutter.pref_background_service_enabled", true)

            if (isEnabled && isBackgroundServiceEnabled) {
                KamBackgroundService.startService(context)
            }
        }
    }
}
