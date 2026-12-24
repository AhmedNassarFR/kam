package com.example.kam

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.util.Log

/** Declared in the manifest, so it runs even when the app's process is not alive. */
class SmsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        try {
            val parts = Telephony.Sms.Intents.getMessagesFromIntent(intent)
            if (parts.isNullOrEmpty()) return
            IncomingMessages.onSms(
                context.applicationContext,
                sender = parts[0].displayOriginatingAddress.orEmpty(),
                body = parts.joinToString("") { it.displayMessageBody.orEmpty() },
                timestamp = parts[0].timestampMillis,
            )
        } catch (e: Exception) {
            Log.e("KamSmsReceiver", "Could not read incoming SMS", e)
        }
        KamBackgroundService.startIfEnabled(context)
    }
}
