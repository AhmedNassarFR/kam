package com.example.kam

import java.util.regex.Pattern

data class QuickParsedResult(
    val amount: String,
    val isExpense: Boolean,
    val description: String
)

object SmsQuickParser {
    private val amountRegex = Pattern.compile(
        "(?:(?:transaction of|amount of|مبلغ|بقيمة|بمبلغ)\\s*(?:EGP|LE|SAR|USD|EUR|AED|ج\\.م|ر\\.س)?\\s*([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?))|" +
        "(?:(?:EGP|LE|SAR|USD|EUR|AED|QAR|KWD|BHD|OMR)\\s*([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?))|" +
        "(?:([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?)\\s*(?:EGP|LE|SAR|USD|EUR|AED|QAR|KWD|BHD|OMR|ج\\.م|جم|جنيه|ر\\.س|ريال))",
        Pattern.CASE_INSENSITIVE
    )

    private val expenseKeywords = listOf(
        "transfer sent", "ipn transfer sent", "debit card", "successful transaction",
        "سحب", "شراء", "خصم", "دفع", "مشتريات", "تحويل إلى", "تحويل صادر",
        "سداد", "فواتير", "حوالة صادرة", "purchase", "debited", "spent",
        "withdrawn", "payment", "paid", "transferred to", "pos purchase", "atm"
    )

    private val incomeKeywords = listOf(
        "transfer received", "ipn transfer received", "إيداع", "ايداع", "إضافة",
        "اضافة", "تحويل وارد", "تم استلام", "استلام", "راتب", "حوالة واردة",
        "مكافأة", "استرداد", "credited", "deposited", "received", "salary", "refund"
    )

    fun quickParse(body: String, sender: String): QuickParsedResult {
        val lowerBody = body.lowercase()

        // Determine kind
        val isIncome = incomeKeywords.any { lowerBody.contains(it) }
        val isExpense = if (isIncome) false else expenseKeywords.any { lowerBody.contains(it) } || true

        // Extract amount
        var amount = "0.00"
        val matcher = amountRegex.matcher(body)
        if (matcher.find()) {
            for (i in 1..matcher.groupCount()) {
                val g = matcher.group(i)
                if (!g.isNullOrEmpty()) {
                    amount = g.replace(",", "")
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
