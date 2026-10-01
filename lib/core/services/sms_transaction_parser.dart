import '../constants/app_enums.dart';

/// Categories detected by the financial transaction parser.
enum SmsCategoryType {
  instaPayReceived,
  instaPaySent,
  purchased,
  other,
}

/// Represents a parsed transaction extracted from a bank SMS or payment push notification.
class ParsedBankTransaction {
  const ParsedBankTransaction({
    required this.amount,
    required this.currency,
    required this.kind,
    required this.categoryType,
    required this.date,
    required this.rawSender,
    required this.rawBody,
    this.merchant,
    this.cardOrAccount,
    this.referenceNumber,
    this.availableBalance,
  });

  final double amount;
  final String currency;
  final TransactionKind kind;
  final SmsCategoryType categoryType;
  final DateTime date;
  final String rawSender;
  final String rawBody;
  final String? merchant;
  final String? cardOrAccount;
  final String? referenceNumber;
  final String? availableBalance;

  /// Main clean title as requested by the user.
  String get displayTitle {
    switch (categoryType) {
      case SmsCategoryType.instaPayReceived:
        return 'InstaPay Received';
      case SmsCategoryType.instaPaySent:
        return 'InstaPay Sent';
      case SmsCategoryType.purchased:
        return 'Purchased';
      case SmsCategoryType.other:
        return kind == TransactionKind.expense ? 'مصروف بنكي' : 'دخل بنكي';
    }
  }

  /// Formatted additional details storing card, account, merchant, ref, and balance.
  String get detailedDescription {
    final parts = <String>[];
    if (merchant != null && merchant!.trim().isNotEmpty) {
      parts.add('المتجر / الجهة: ${merchant!.trim()}');
    }
    if (cardOrAccount != null && cardOrAccount!.trim().isNotEmpty) {
      parts.add('البطاقة / الحساب: ${cardOrAccount!.trim()}');
    }
    if (referenceNumber != null && referenceNumber!.trim().isNotEmpty) {
      parts.add('رقم المرجع: ${referenceNumber!.trim()}');
    }
    if (availableBalance != null && availableBalance!.trim().isNotEmpty) {
      parts.add('الرصيد المتاح: ${availableBalance!.trim()}');
    }
    if (rawSender.trim().isNotEmpty) {
      parts.add('المصدر: ${rawSender.trim()}');
    }
    return parts.join('\n');
  }
}

/// High-precision, generic financial parser for bank SMS and InstaPay push notifications.
abstract final class SmsTransactionParser {
  /// Converts Eastern Arabic numerals (٠١٢٣٤٥٦٧٨٩) to standard ASCII digits.
  static String normalizeDigits(String input) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    const western = '0123456789';
    var output = input;
    for (var i = 0; i < 10; i++) {
      output = output.replaceAll(eastern[i], western[i]);
    }
    return output;
  }

  /// Keywords indicating an expense.
  static const List<String> _expenseKeywords = [
    'خصم',
    'تم خصم',
    'سحب',
    'تم سحب',
    'سحب نقدي',
    'صراف',
    'ماكينة',
    'تنفيذ تحويل',
    'تحويل من',
    'تحويل صادر',
    'إرسال تحويل',
    'إرسال',
    'ارسال',
    'شراء',
    'عملية شراء',
    'مشتريات',
    'دفع',
    'دفعت',
    'تم دفع',
    'سداد',
    'فواتير',
    'حوالة صادرة',
    'transfer sent',
    'ipn transfer sent',
    'debit card',
    'credit card',
    'successful transaction',
    'purchase',
    'debited',
    'deducted',
    'spent',
    'withdrawn',
    'withdrawal',
    'cash withdrawal',
    'payment',
    'paid',
    'transferred to',
    'sent with amount',
    'sent to',
    'you have sent',
    'you have transferred',
    'pos purchase',
    'pos',
    'atm',
  ];

  /// Keywords indicating income.
  static const List<String> _incomeKeywords = [
    'إضافة',
    'تم إضافة',
    'اضافة',
    'تم اضافة',
    'لحسابكم',
    'إلى حسابكم',
    'الى حسابكم',
    'إيداع',
    'ايداع',
    'تم إيداع',
    'تم ايداع',
    'تحويل وارد',
    'تم استلام',
    'استلام',
    'حوالة واردة',
    'راتب',
    'مكافأة',
    'استرداد',
    'مرتجع',
    'transfer received',
    'ipn transfer received',
    'you have received',
    'credited',
    'deposited',
    'received',
    'salary',
    'refund',
    'inward transfer',
    'transferred to your account',
    'added to your account',
  ];

  /// Parses a bank SMS or InstaPay push notification into a [ParsedBankTransaction].
  static ParsedBankTransaction? parse(String sender, String body, [DateTime? messageDate]) {
    final normalized = normalizeDigits(body);
    final lower = normalized.toLowerCase();
    var date = messageDate ?? DateTime.now();

    // Quick filter: Must contain at least one banking or financial indicator
    final hasFinancialKeyword = _expenseKeywords.any((k) => lower.contains(k)) ||
        _incomeKeywords.any((k) => lower.contains(k)) ||
        lower.contains('egp') ||
        lower.contains('جم') ||
        lower.contains('ج.م') ||
        lower.contains('جنيه') ||
        lower.contains('le') ||
        lower.contains('sar') ||
        lower.contains('usd') ||
        lower.contains('bal') ||
        lower.contains('المتاح') ||
        lower.contains('الرصيد') ||
        lower.contains('instapay') ||
        lower.contains('@instapay') ||
        lower.contains('ipn') ||
        lower.contains('استلام نقود') ||
        lower.contains('إرسال نقود') ||
        lower.contains('ارسال نقود');

    if (!hasFinancialKeyword) {
      return null;
    }

    // ── 1. Detect Currency ───────────────────────────────────────────────────
    var detectedCurrency = 'EGP';
    if (lower.contains('sar') || lower.contains('ر.س') || lower.contains('ريال')) {
      detectedCurrency = 'SAR';
    } else if (lower.contains('usd') || lower.contains('dollar') || lower.contains('دولار') || normalized.contains(r'$')) {
      detectedCurrency = 'USD';
    } else if (lower.contains('eur') || lower.contains('يورو') || normalized.contains('€')) {
      detectedCurrency = 'EUR';
    } else if (lower.contains('aed') || lower.contains('درهم')) {
      detectedCurrency = 'AED';
    } else {
      detectedCurrency = 'EGP';
    }

    // ── 2. Extract Available Balance (first, so we don't confuse it with amount) ─
    String? availableBalance;
    final balMatch = RegExp(
      r'(?:available bal(?:ance)?\.?|your available bal|الرصيد المتاح|رصيدك المتاح|المتاح|الرصيد الحالى|الرصيد الحالي|الرصيد المتبقي|الرصيد)\.?:?\s*(?:EGP|LE|SAR|USD|EUR|AED|ج\.م|جم)?\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)\s*(?:EGP|LE|SAR|USD|EUR|AED|ج\.م|جم)?',
      caseSensitive: false,
    ).firstMatch(normalized);

    double? balanceVal;
    if (balMatch != null && balMatch.groupCount >= 1) {
      final balStr = balMatch.group(1)?.replaceAll(',', '');
      balanceVal = double.tryParse(balStr ?? '');
      if (balanceVal != null) {
        availableBalance = '$balanceVal $detectedCurrency';
      }
    }

    // ── 3. Extract Transaction Amount ────────────────────────────────────────
    double? extractedAmount;

    // Pattern A: Transaction verb followed by amount
    // e.g. "بمبلغ 100.00 جم" / "تم خصم 3200 EGP" / "amount of EGP 5000.00" / "received 10.00 EGP" / "سحب 1000 جم" / "استلام نقود ... 50 جم"
    final verbAmountPattern = RegExp(
      r'(?:بمبلغ|مبلغ|بقيمة|قيمة|خصم|تم خصم|سحب|تم سحب|سحب نقدي|شراء|تم شراء|مشتريات|دفع|تم دفع|دفعت|سداد|إضافة|تم إضافة|اضافة|تم اضافة|إيداع|ايداع|تم ايداع|تم إيداع|استلام نقود|إرسال نقود|ارسال نقود|amount(?:\s+of)?|transaction(?:\s+of)?|received|sent|transferred|having spent|paid|withdrawn)\s*:?\s*(?:EGP|LE|L\.E|SAR|USD|EUR|AED|ج\.م|جم|جنيه|ر\.س)?\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final verbMatch = verbAmountPattern.firstMatch(normalized);
    if (verbMatch != null && verbMatch.groupCount >= 1) {
      final aStr = verbMatch.group(1)?.replaceAll(',', '');
      final val = double.tryParse(aStr ?? '');
      if (val != null && val > 0 && val != balanceVal) {
        extractedAmount = val;
      }
    }

    // Pattern B: Currency followed by number (e.g. "EGP 241.50", "EGP 5000.00", "جم 100")
    if (extractedAmount == null) {
      final currFirstPattern = RegExp(
        r'(?:EGP|LE|L\.E|SAR|USD|EUR|AED|ج\.م|جم|جنيه|ر\.س)\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
        caseSensitive: false,
      );
      for (final m in currFirstPattern.allMatches(normalized)) {
        final aStr = m.group(1)?.replaceAll(',', '');
        final val = double.tryParse(aStr ?? '');
        if (val != null && val > 0 && val != balanceVal) {
          extractedAmount = val;
          break;
        }
      }
    }

    // Pattern C: Number followed by currency (e.g. "3200 EGP", "10.00 EGP", "100.00 جم")
    if (extractedAmount == null) {
      final numFirstPattern = RegExp(
        r'([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)\s*(?:EGP|LE|L\.E|SAR|USD|EUR|AED|ج\.م|جم|جنيه|ر\.س|ريال|درهم|دولار)',
        caseSensitive: false,
      );
      for (final m in numFirstPattern.allMatches(normalized)) {
        final aStr = m.group(1)?.replaceAll(',', '');
        final val = double.tryParse(aStr ?? '');
        if (val != null && val > 0 && val != balanceVal) {
          extractedAmount = val;
          break;
        }
      }
    }

    // If still no valid transaction amount found, it is not a financial transaction
    if (extractedAmount == null) {
      return null;
    }

    // ── 4. Classify Transaction Kind (Income/Expense) & Category ─────────────
    var kind = TransactionKind.expense;
    var categoryType = SmsCategoryType.other;

    final isInstaPay = lower.contains('instapay') ||
        lower.contains('@instapay') ||
        lower.contains('تحويل لحظي') ||
        lower.contains('ipn') ||
        lower.contains('استلام نقود') ||
        lower.contains('إرسال نقود') ||
        lower.contains('ارسال نقود') ||
        sender.toLowerCase().contains('instapay');

    if (isInstaPay) {
      final isExplicitSent = lower.contains('إرسال نقود') ||
          lower.contains('ارسال نقود') ||
          lower.contains('you have sent') ||
          lower.contains('ipn transfer sent') ||
          lower.contains('تحويل صادر') ||
          lower.contains('تنفيذ تحويل من حسابكم');

      final isInstaPayIncome = !isExplicitSent &&
          (lower.contains('استلام نقود') ||
              lower.contains('received') ||
              lower.contains('إضافة') ||
              lower.contains('اضافة') ||
              lower.contains('لحسابكم') ||
              lower.contains('إلى حسابكم') ||
              lower.contains('الى حسابكم') ||
              lower.contains('استلام') ||
              lower.contains('وارد'));

      if (isInstaPayIncome) {
        kind = TransactionKind.income;
        categoryType = SmsCategoryType.instaPayReceived;
      } else {
        kind = TransactionKind.expense;
        categoryType = SmsCategoryType.instaPaySent;
      }
    } else {
      // General bank SMS
      var isIncome = false;
      for (final kw in _incomeKeywords) {
        if (lower.contains(kw)) {
          isIncome = true;
          break;
        }
      }

      if (isIncome) {
        kind = TransactionKind.income;
        categoryType = SmsCategoryType.other;
      } else {
        kind = TransactionKind.expense;
        // As per user specification: Bank SMS expenses are for purchases (card/POS)
        // or ATM cash withdrawals, both of which are categorized as 'Purchased'.
        categoryType = SmsCategoryType.purchased;
      }
    }

    // ── 5. Extract Date & Time from Message Body ─────────────────────────────
    // Arabic: "يوم 09-30 الساعة 18:49" or "يوم30/09/26 الساعة18:16"
    final arDateTimePattern = RegExp(
      r'يوم\s*([0-9]{1,4}[/-][0-9]{1,2}(?:[/-][0-9]{1,4})?)\s*الساعة\s*([0-9]{1,2}:[0-9]{2}(?:\s*(?:AM|PM|ص|م))?)',
      caseSensitive: false,
    );
    final arDtMatch = arDateTimePattern.firstMatch(normalized);
    if (arDtMatch != null) {
      try {
        final dStr = arDtMatch.group(1)!;
        final tStr = arDtMatch.group(2)!;
        final dParts = dStr.split(RegExp(r'[/-]'));
        int day = date.day;
        int month = date.month;
        int year = date.year;

        if (dParts.length == 2) {
          month = int.parse(dParts[0]);
          day = int.parse(dParts[1]);
        } else if (dParts.length == 3) {
          if (int.parse(dParts[0]) > 31) {
            year = int.parse(dParts[0]);
            month = int.parse(dParts[1]);
            day = int.parse(dParts[2]);
          } else {
            day = int.parse(dParts[0]);
            month = int.parse(dParts[1]);
            year = int.parse(dParts[2]);
            if (year < 100) year += 2000;
          }
        }

        final isPm = tStr.toUpperCase().contains('PM') || tStr.contains('م');
        final isAm = tStr.toUpperCase().contains('AM') || tStr.contains('ص');
        final cleanTime = tStr.replaceAll(RegExp(r'[^0-9:]'), '');
        final tParts = cleanTime.split(':');
        var hour = int.parse(tParts[0]);
        final minute = int.parse(tParts[1]);

        if (isPm && hour < 12) hour += 12;
        if (isAm && hour == 12) hour = 0;

        date = DateTime(year, month, day, hour, minute);
      } catch (_) {
        // Fallback to message arrival date
      }
    } else {
      // English: "on 01/09 at 02:22 AM"
      final enDtMatch = RegExp(
        r'on\s+([0-9]{1,2}/[0-9]{1,2}(?:/[0-9]{2,4})?)\s+at\s+([0-9]{1,2}:[0-9]{1,2}(?:\s*(?:AM|PM|am|pm))?)',
        caseSensitive: false,
      ).firstMatch(normalized);
      if (enDtMatch != null) {
        try {
          final dateParts = enDtMatch.group(1)!.split('/');
          final day = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          final year = dateParts.length > 2 ? int.parse(dateParts[2]) : date.year;

          final timeStr = enDtMatch.group(2)!.trim();
          final isPm = timeStr.toUpperCase().contains('PM');
          final isAm = timeStr.toUpperCase().contains('AM');
          final cleanTime = timeStr.replaceAll(RegExp(r'[^0-9:]'), '');
          final tParts = cleanTime.split(':');
          var hour = int.parse(tParts[0]);
          final minute = int.parse(tParts[1]);

          if (isPm && hour < 12) hour += 12;
          if (isAm && hour == 12) hour = 0;

          date = DateTime(year < 100 ? 2000 + year : year, month, day, hour, minute);
        } catch (_) {}
      }
    }

    // ── 6. Extract Card or Account ───────────────────────────────────────────
    String? cardOrAccount;

    // Pattern: "من حسابكم رقم 0130" or "لحسابكم رقم 0130" or "حساب رقم 0130"
    final accMatch = RegExp(
      r'(?:حسابكم رقم|لحسابكم رقم|من حسابكم رقم|حساب رقم|حساب)\s*([0-9*]{3,})',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (accMatch != null) {
      cardOrAccount = 'حساب ${accMatch.group(1)}';
    }

    // Pattern: "بطاقة الخصم المباشر رقم1405" or "Debit Card **0359"
    if (cardOrAccount == null) {
      final cardMatch = RegExp(
        r'(?:Your\s+)?(بطاقة الخصم المباشر(?:\s*رقم)?\s*[0-9*]{4}|بطاقة(?:\s*رقم)?\s*[0-9*]{4}|Debit Card\s*[*0-9]{4,6}|Credit Card\s*[*0-9]{4,6}|Card\s*[*0-9]{4,6})',
        caseSensitive: false,
      ).firstMatch(normalized);
      if (cardMatch != null) {
        cardOrAccount = cardMatch.group(1)?.trim();
      }
    }

    // English on/from 8415
    if (cardOrAccount == null) {
      final onMatch = RegExp(r'(?:on|from)\s+([0-9]{4})\b').firstMatch(normalized);
      if (onMatch != null) {
        cardOrAccount = 'حساب ${onMatch.group(1)}';
      }
    }

    // ── 7. Extract Reference Number ──────────────────────────────────────────
    String? referenceNumber;
    final refMatch = RegExp(
      r'(?:رقم مرجعي|الرقم المرجعي|مرجعي|Ref#?|Reference#?)\s*:?\s*([a-zA-Z0-9]+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (refMatch != null) {
      referenceNumber = 'Ref# ${refMatch.group(1)}';
    }

    // ── 8. Extract Merchant / Beneficiary / Sender / ATM ────────────────────
    String? merchant;

    // InstaPay Address (e.g. "heba.abdo80@instapay")
    final ipaMatch = RegExp(r'([a-zA-Z0-9._-]+@instapay)', caseSensitive: false).firstMatch(normalized);
    if (ipaMatch != null) {
      merchant = ipaMatch.group(1);
    }

    // ATM or Merchant after "عند" or "لدى" or "@" or "من صراف آلي" / "من ماكينة"
    if (merchant == null) {
      final atMatch = RegExp(
        r'(?:عند|لدى|@|من ماكينة|ماكينة|من صراف آلي|صراف آلي)\s*([A-Za-z0-9\u0600-\u06FF\s_-]+?)(?=\s+(?:يوم|بتاريخ|الساعة|المتاح|your available|bal|for lost|للمزيد|$))',
        caseSensitive: false,
      ).firstMatch(normalized);
      if (atMatch != null && atMatch.group(1)?.trim().isNotEmpty == true) {
        merchant = atMatch.group(1)?.trim();
      }
    }

    // Person name after "إلى" or "من" (e.g. "إلى AHMED H** A M****" or "من AHMED HAZEM...")
    if (merchant == null) {
      final personMatch = RegExp(
        r'(?:إلى|الى|من|to|from)\s+([A-Za-z\u0600-\u06FF\s*]+?)(?=\s+(?:رقم مرجعي|مرجعي|يوم|بتاريخ|الساعة|ref|on|at|للمزيد|$))',
        caseSensitive: false,
      ).firstMatch(normalized);
      if (personMatch != null && personMatch.group(1)?.trim().isNotEmpty == true) {
        final rawName = personMatch.group(1)?.trim();
        // Ignore generic words like "حسابكم" or "بطاقة"
        if (rawName != null &&
            !rawName.contains('حساب') &&
            !rawName.contains('بطاقة') &&
            rawName.length > 2) {
          merchant = rawName;
        }
      }
    }

    // English merchant after "at X"
    if (merchant == null && !lower.contains('ipn transfer')) {
      final merchantEn = RegExp(
        r'(?:at|merchant)\s+([^\.,\n\r]+?)(?=\s+(?:on|balance|ending|using|your|$))',
        caseSensitive: false,
      ).firstMatch(normalized);
      if (merchantEn != null && merchantEn.group(1)?.trim().isNotEmpty == true) {
        merchant = merchantEn.group(1)?.trim();
      }
    }

    return ParsedBankTransaction(
      amount: extractedAmount,
      currency: detectedCurrency,
      kind: kind,
      categoryType: categoryType,
      date: date,
      rawSender: sender,
      rawBody: body,
      merchant: merchant,
      cardOrAccount: cardOrAccount,
      referenceNumber: referenceNumber,
      availableBalance: availableBalance,
    );
  }
}
