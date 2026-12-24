package com.example.kam

import android.content.Context
import org.json.JSONArray

/** What the Flutter side last synced, readable when no Flutter engine is running. */
class KamSettings private constructor(
    val smsEnabled: Boolean,
    val backgroundServiceEnabled: Boolean,
    val senders: List<String>,
    val examples: List<QuickParser.Example>,
    val language: String,
    val currency: String,
) {
    val tracksInBackground get() = smsEnabled && backgroundServiceEnabled
    val isArabic get() = language.startsWith("ar", ignoreCase = true)

    companion object {
        const val PREFS = "FlutterSharedPreferences"
        const val KEY_SMS_ENABLED = "flutter.pref_sms_enabled"
        const val KEY_SERVICE_ENABLED = "flutter.pref_background_service_enabled"
        const val KEY_SENDERS = "flutter.pref_sms_senders_raw"
        const val KEY_EXAMPLES = "flutter.pref_sms_examples_raw"
        const val KEY_LANGUAGE = "flutter.pref_app_language"
        const val KEY_CURRENCY = "flutter.pref_app_currency"

        private val DEFAULT_SENDERS = listOf(
            "19623", "19888", "16607", "19700", "19555", "19988", "19033", "19322", "19666",
            "cib", "nbe", "qnb", "banquemisr", "bm", "vodafonecash", "orangecash", "etisalatcash",
            "wepay", "instapay", "alrajhi", "snb", "alinma", "emiratesnbd", "adcb", "fawry",
        )

        fun read(context: Context): KamSettings {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            return KamSettings(
                smsEnabled = prefs.getBoolean(KEY_SMS_ENABLED, false),
                backgroundServiceEnabled = prefs.getBoolean(KEY_SERVICE_ENABLED, true),
                senders = parseSenders(prefs.getString(KEY_SENDERS, null)),
                examples = parseExamples(prefs.getString(KEY_EXAMPLES, null)),
                language = prefs.getString(KEY_LANGUAGE, "ar") ?: "ar",
                currency = prefs.getString(KEY_CURRENCY, "EGP") ?: "EGP",
            )
        }

        private fun parseSenders(raw: String?): List<String> {
            if (raw.isNullOrEmpty()) return DEFAULT_SENDERS
            return try {
                val array = JSONArray(raw)
                (0 until array.length()).map { array.getString(it).trim().lowercase() }
            } catch (_: Exception) {
                DEFAULT_SENDERS
            }
        }

        private fun parseExamples(raw: String?): List<QuickParser.Example> {
            if (raw.isNullOrEmpty()) return emptyList()
            return try {
                val array = JSONArray(raw)
                (0 until array.length()).map {
                    val item = array.getJSONObject(it)
                    val words = item.getJSONArray("words")
                    QuickParser.Example(
                        words = (0 until words.length()).map(words::getString).toSet(),
                        isExpense = item.getBoolean("expense"),
                        amountIndex = item.getInt("amountIndex"),
                    )
                }
            } catch (_: Exception) {
                emptyList()
            }
        }
    }
}
