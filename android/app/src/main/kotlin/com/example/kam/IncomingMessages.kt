package com.example.kam

import android.content.Context
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject

/**
 * Every bank SMS and payment notification passes through here, whichever component
 * saw it. Messages are queued on disk and the Flutter side records them the next
 * time it runs, so nothing depends on the app being open when they arrive.
 */
object IncomingMessages {
    private const val TAG = "KamIncoming"
    private const val KEY_QUEUE = "kam_pending_background_sms"
    private const val KEY_SEEN = "kam_seen_messages"
    private const val SEEN_WINDOW_MS = 3 * 60_000L
    private const val MAX_QUEUE = 300

    fun onSms(context: Context, sender: String, body: String, timestamp: Long) {
        val settings = KamSettings.read(context)
        if (!settings.smsEnabled || body.isBlank()) return
        val wanted = isListedSender(sender, settings.senders) ||
            QuickParser.matchesExample(body, settings.examples) ||
            QuickParser.looksLikeBankMessage(body)
        if (wanted) accept(context, settings, sender, body, timestamp)
    }

    fun onPaymentNotification(context: Context, source: String, body: String, timestamp: Long) {
        val settings = KamSettings.read(context)
        if (settings.smsEnabled) accept(context, settings, source, body, timestamp)
    }

    private fun accept(context: Context, settings: KamSettings, sender: String, body: String, timestamp: Long) {
        try {
            // The broadcast receiver and the inbox observer both report the same SMS,
            // and apps re-post their notifications.
            if (!firstSighting(context, sender, body)) return

            val appOpen = MainActivity.isForeground
            var notified = false
            if (!appOpen) {
                QuickParser.parse(body, settings.examples)?.let {
                    TransactionNotifier.show(context, it.amount, it.isExpense, sender, settings, timestamp)
                    notified = true
                }
            }
            enqueue(context, sender, body, timestamp, notified)
            if (appOpen) MainActivity.announcePending()
        } catch (e: Exception) {
            Log.e(TAG, "Could not queue message", e)
        }
    }

    private fun isListedSender(sender: String, listed: List<String>): Boolean {
        val from = sender.trim().lowercase()
        if (from.isEmpty()) return false
        // Short names like "bm" would otherwise match inside unrelated senders.
        return listed.any { it.isNotEmpty() && if (it.length <= 3) from == it else from.contains(it) }
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(KamSettings.PREFS, Context.MODE_PRIVATE)

    @Synchronized
    private fun firstSighting(context: Context, sender: String, body: String): Boolean {
        val now = System.currentTimeMillis()
        val seen = try {
            JSONObject(prefs(context).getString(KEY_SEEN, null) ?: "{}")
        } catch (_: Exception) {
            JSONObject()
        }
        val recent = JSONObject()
        for (key in seen.keys()) {
            val at = seen.optLong(key)
            if (now - at < SEEN_WINDOW_MS) recent.put(key, at)
        }
        val key = "${sender.trim().lowercase()}|${body.trim()}".hashCode().toString()
        val first = !recent.has(key)
        recent.put(key, now)
        prefs(context).edit().putString(KEY_SEEN, recent.toString()).apply()
        return first
    }

    private fun readQueue(context: Context): JSONArray = try {
        JSONArray(prefs(context).getString(KEY_QUEUE, null) ?: "[]")
    } catch (_: Exception) {
        JSONArray()
    }

    @Synchronized
    private fun enqueue(context: Context, sender: String, body: String, timestamp: Long, notified: Boolean) {
        val queue = readQueue(context)
        queue.put(
            JSONObject()
                .put("sender", sender)
                .put("body", body)
                .put("date", timestamp)
                .put("notified", notified)
        )
        while (queue.length() > MAX_QUEUE) queue.remove(0)
        prefs(context).edit().putString(KEY_QUEUE, queue.toString()).apply()
    }

    @Synchronized
    fun pending(context: Context): List<Map<String, Any>> {
        val queue = readQueue(context)
        return (0 until queue.length()).map {
            val item = queue.getJSONObject(it)
            mapOf(
                "sender" to item.optString("sender"),
                "body" to item.optString("body"),
                "date" to item.optLong("date", System.currentTimeMillis()),
                "notified" to item.optBoolean("notified", true),
            )
        }
    }

    /** Removes the oldest [count] entries, once Flutter has recorded them. */
    @Synchronized
    fun acknowledge(context: Context, count: Int) {
        val queue = readQueue(context)
        val rest = JSONArray()
        for (i in count until queue.length()) rest.put(queue.get(i))
        prefs(context).edit().putString(KEY_QUEUE, rest.toString()).apply()
    }
}
