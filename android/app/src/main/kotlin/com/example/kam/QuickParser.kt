package com.example.kam

/**
 * Enough of the Dart parser (sms_transaction_parser.dart) to word a notification
 * while the app is closed. The Dart parser stays the one that records the
 * transaction; keep the direction rules here in step with it.
 */
object QuickParser {
    class Result(val amount: Double, val isExpense: Boolean)
    class Example(val words: Set<String>, val isExpense: Boolean, val amountIndex: Int)

    private const val NUM = """(\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?)"""
    private const val CUR =
        """(?:(?<![a-z])(?:egp|le|l\.e\.?|sar|usd|eur|aed)(?![a-z])|ج\.م\.?|جم|جنيها?|ر\.س|ريال|درهم|دولار|\$|€)"""

    private val number = Regex(NUM)
    private val notLetters = Regex("""[^\p{L}]+""")
    private val currencyAmount = Regex("""$CUR\s*$NUM|$NUM\s*$CUR""")
    private val verbAmount = Regex(
        """(?:بمبلغ|مبلغ|بقيمه|قيمه|خصم|سحب|شراء|دفع|سداد|اضافه|ايداع|استلام|ارسال|amount of|transaction of|received|sent|transferred|spent|paid|withdrawn)\s*:?\s*$NUM(?![\d.,]*\s*%)"""
    )
    private val balance = Regex(
        """(?:available bal(?:ance)?|avail\.? bal(?:ance)?|balance|الرصيد المتاح|رصيدك المتاح|رصيدكم|الرصيد|المتاح|رصيد)[^\d]{0,20}?$NUM"""
    )
    private val notATransaction = Regex(
        """(?:otp|code|passcode|رمز التحقق|كود التحقق|رمز التفعيل|كود التفعيل)\s*(?:is|هو)?\s*:?\s*\d{4,8}\b""" +
            """|\b\d{4,8}\s*(?:is your|هو رمز|هو كود)""" +
            """|declined|rejected|failed|unsuccessful|insufficient|مرفوض|رفض|فشل|لم تتم|تعذر|غير كاف""" +
            """|payment request|طلب دفع|طلب تحويل|المبلغ المستحق|minimum due"""
    )
    private val refund = Regex("""refund|reversed|reversal|استرداد|مرتجع|رد مبلغ""")
    private val fromMine = Regex(
        """from your (?:account|card|wallet|acc)|from you\b|من حساب(?:كم|ك)|من بطاق(?:تكم|تك|ه)|من محفظ(?:تكم|تك)|منك"""
    )
    private val toMine = Regex(
        """to your (?:account|card|wallet|acc)|(?:ل|الي |في )حساب(?:كم|ك)|(?:ل|الي |في )محفظ(?:تكم|تك)|(?:ل|الي )بطاق(?:تكم|تك)"""
    )
    private val outVerb = Regex(
        """received by|has received|\bsent\b|\bpaid\b|\bspent\b|debited|deducted|charged|purchase|withdraw""" +
            """|transferred to|transfer to|payment (?:of|to|at)|successful transaction|transaction of|\bpos\b|\batm\b""" +
            """|خصم|سحب|شراء|مشتريات|ارسال|ارسلت|تحويل الي|تحويل صادر|حواله صادره|سداد|دفع"""
    )
    private val inVerb = Regex(
        """\breceived\b|credited|deposit|salary|inward|added to|اضافه|ايداع|استلام|استلمت|تحويل وارد|حواله وارده|راتب"""
    )
    private val card = Regex("""card|بطاق""")
    private val bankWording = Regex(
        """instapay|\bipn\b|تحويل لحظي|تم خصم|تم اضافه|الرصيد المتاح|رقم مرجعي|debit card|credit card|available bal"""
    )

    private fun fold(text: String): String {
        val out = StringBuilder(text.length)
        for (c in text.lowercase()) {
            out.append(
                when (c) {
                    in '٠'..'٩' -> '0' + (c - '٠')
                    'أ', 'إ', 'آ' -> 'ا'
                    'ى' -> 'ي'
                    'ة' -> 'ه'
                    else -> c
                }
            )
        }
        return out.toString()
    }

    private fun words(text: String) = text.split(notLetters).filter { it.length > 1 }.toSet()

    private fun numbers(text: String) =
        number.findAll(text).map { it.groupValues[1].replace(",", "").toDoubleOrNull() ?: 0.0 }.toList()

    private fun matchExample(text: String, examples: List<Example>): Example? {
        if (examples.isEmpty()) return null
        val mine = words(text)
        return examples
            .filter { it.words.isNotEmpty() }
            .map { it to 2.0 * mine.intersect(it.words).size / (mine.size + it.words.size) }
            .filter { it.second >= 0.6 }
            .maxByOrNull { it.second }
            ?.first
    }

    private fun isExpense(text: String): Boolean? {
        if (refund.containsMatchIn(text)) return false
        val out = fromMine.containsMatchIn(text)
        val incoming = toMine.containsMatchIn(text)
        if (out != incoming) return out

        val outAt = outVerb.find(text)?.range?.first
        val inAt = inVerb.find(text)?.range?.first
        return when {
            outAt == null && inAt == null -> if (card.containsMatchIn(text)) true else null
            inAt == null -> true
            outAt == null -> false
            else -> outAt <= inAt
        }
    }

    private fun amount(text: String): Double? {
        val skip = balance.find(text)?.range
        for (pattern in listOf(currencyAmount, verbAmount)) {
            for (m in pattern.findAll(text)) {
                if (skip != null && m.range.first in skip) continue
                val raw = m.groupValues.drop(1).firstOrNull { it.isNotEmpty() } ?: continue
                val value = raw.replace(",", "").toDoubleOrNull() ?: continue
                if (value > 0) return value
            }
        }
        return null
    }

    /** True when the wording alone marks a bank or wallet message from an unlisted sender. */
    fun looksLikeBankMessage(body: String) = bankWording.containsMatchIn(fold(body))

    fun matchesExample(body: String, examples: List<Example>) = matchExample(fold(body), examples) != null

    fun parse(body: String, examples: List<Example>): Result? {
        val text = fold(body)
        val example = matchExample(text, examples)
        if (example == null && notATransaction.containsMatchIn(text)) return null

        val expense = example?.isExpense ?: isExpense(text) ?: return null
        val fromExample = example?.let { numbers(text).getOrNull(it.amountIndex) }?.takeIf { it > 0 }
        val value = fromExample ?: amount(text) ?: return null
        return Result(value, expense)
    }
}
