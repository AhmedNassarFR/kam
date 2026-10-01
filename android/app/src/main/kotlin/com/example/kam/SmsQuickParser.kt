package com.example.kam

import java.util.regex.Pattern

data class QuickParsedResult(
    val amount: String,
    val isExpense: Boolean,
    val description: String
)

object SmsQuickParser {
    private fun normalizeDigits(input: String): String {
        val eastern = "٠١٢٣٤٥٦٧٨٩"
        val western = "0123456789"
        var out = input
        for (i in 0 until 10) {
            out = out.replace(eastern[i], western[i])
        }
        return out
    }

    private val verbAmountRegex = Pattern.compile(
        "(?:بمبلغ|مبلغ|بقيمة|قيمة|خصم|تم خصم|إضافة|تم إضافة|اضافة|تم اضافة|سحب|شراء|دفعت|دفع|amount of|transaction of|received|sent|transferred|having spent)\\s*(?:EGP|LE|L\\.E|SAR|USD|EUR|AED|ج\\.م|جم|جنيه|ر\\.س)?\\s*([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?)",
        Pattern.CASE_INSENSITIVE
    )

    private val currencyFirstRegex = Pattern.compile(
        "(?:EGP|LE|L\\.E|SAR|USD|EUR|AED|ج\\.م|جم|جنيه|ر\\.س)\\s*([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?)",
        Pattern.CASE_INSENSITIVE
    )

    private val numberFirstRegex = Pattern.compile(
        "([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?)\\s*(?:EGP|LE|L\\.E|SAR|USD|EUR|AED|ج\\.م|جم|جنيه|ر\\.س|ريال|درهم|دولار)",
        Pattern.CASE_INSENSITIVE
    )

    private val balRegex = Pattern.compile(
        "(?:available bal(?:ance)?|your available bal|الرصيد المتاح|رصيدك المتاح|المتاح)\\.?:?\\s*(?:EGP|LE|SAR|USD|EUR|AED|ج\\.م|جم)?\\s*([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?)",
        Pattern.CASE_INSENSITIVE
    )

    private val expenseKeywords = listOf(
        "transfer sent", "ipn transfer sent", "debit card", "successful transaction",
        "سحب", "شراء", "خصم", "تم خصم", "دفع", "مشتريات", "تحويل إلى", "تحويل صادر",
        "تنفيذ تحويل", "من حسابكم", "سداد", "فواتير", "حوالة صادرة", "إرسال نقود", "ارسال نقود",
        "purchase", "debited", "spent", "withdrawn", "payment", "paid", "transferred to",
        "sent to", "you have sent", "you have transferred", "pos purchase", "atm"
    )

    private val incomeKeywords = listOf(
        "transfer received", "ipn transfer received", "إيداع", "ايداع", "إضافة",
        "تم إضافة", "اضافة", "لحسابكم", "إلى حسابكم", "تحويل وارد", "تم استلام",
        "استلام", "استلام نقود", "راتب", "حوالة واردة", "مكافأة", "استرداد", "credited",
        "deposited", "received", "you have received", "salary", "refund"
    )

    fun quickParse(body: String, sender: String): QuickParsedResult {
        val normalized = normalizeDigits(body)
        val lowerBody = normalized.lowercase()

        // 1. Identify and exclude balance
        var balVal = ""
        val balMatcher = balRegex.matcher(normalized)
        if (balMatcher.find()) {
            balVal = balMatcher.group(1)?.replace(",", "") ?: ""
        }

        // 2. Determine kind
        val isInstaPay = lowerBody.contains("instapay") || lowerBody.contains("@instapay") ||
                lowerBody.contains("تحويل لحظي") || lowerBody.contains("ipn") ||
                lowerBody.contains("استلام نقود") || lowerBody.contains("إرسال نقود") || lowerBody.contains("ارسال نقود")

        val isIncome = if (isInstaPay) {
            val isExplicitSent = lowerBody.contains("إرسال نقود") || lowerBody.contains("ارسال نقود") || lowerBody.contains("you have sent")
            !isExplicitSent && (lowerBody.contains("received") || lowerBody.contains("استلام نقود") || lowerBody.contains("إضافة") || lowerBody.contains("لحسابكم") || lowerBody.contains("استلام"))
        } else {
            incomeKeywords.any { lowerBody.contains(it) }
        }

        val isExpense = !isIncome

        // 3. Extract amount
        var amount = "0.00"
        val vMatcher = verbAmountRegex.matcher(normalized)
        if (vMatcher.find()) {
            val a = vMatcher.group(1)?.replace(",", "")
            if (!a.isNullOrEmpty() && a != balVal) {
                amount = a
            }
        }

        if (amount == "0.00") {
            val cMatcher = currencyFirstRegex.matcher(normalized)
            while (cMatcher.find()) {
                val a = cMatcher.group(1)?.replace(",", "")
                if (!a.isNullOrEmpty() && a != balVal) {
                    amount = a
                    break
                }
            }
        }

        if (amount == "0.00") {
            val nMatcher = numberFirstRegex.matcher(normalized)
            while (nMatcher.find()) {
                val a = nMatcher.group(1)?.replace(",", "")
                if (!a.isNullOrEmpty() && a != balVal) {
                    amount = a
                    break
                }
            }
        }

        val description = "$sender • ${if (isExpense) "خصم / مدفوعات" else "إيداع / استلام"}"

        return QuickParsedResult(
            amount = amount,
            isExpense = isExpense,
            description = description
        )
    }
}
