import '../constants/app_enums.dart';

enum SmsCategoryType {
  instaPayReceived,
  instaPaySent,
  purchased,
  other,
}

/// A transaction read from a bank SMS or a payment notification.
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

/// A message the user marked as spending or income. Messages worded like it are
/// read the same way, whatever the built-in rules would say.
class SmsExample {
  const SmsExample({
    required this.body,
    required this.kind,
    required this.amount,
    required this.amountIndex,
  });

  factory SmsExample.fromJson(Map<String, dynamic> json) => SmsExample(
        body: json['body'] as String,
        kind: TransactionKind.values.byName(json['kind'] as String),
        amount: (json['amount'] as num).toDouble(),
        amountIndex: json['amountIndex'] as int,
      );

  final String body;
  final TransactionKind kind;

  /// The amount as it reads in [body], shown back to the user as a check.
  final double amount;

  /// Which of the numbers in the text is the amount, counting from zero.
  final int amountIndex;

  Map<String, dynamic> toJson() => {
        'body': body,
        'kind': kind.name,
        'amount': amount,
        'amountIndex': amountIndex,
      };
}

/// Reads bank SMS and InstaPay notifications in Arabic and English.
abstract final class SmsTransactionParser {
  static String normalizeDigits(String input) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    const western = '0123456789';
    var output = input;
    for (var i = 0; i < 10; i++) {
      output = output.replaceAll(eastern[i], western[i]);
    }
    return output;
  }

  // Alef, ya and ta-marbuta variants fold one-for-one, so offsets still line up
  // with the unfolded text.
  static String _fold(String input) => input
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');

  static const _num = r'(\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?)';
  static const _cur =
      r'(?:(?<![a-z])(?:egp|le|l\.e\.?|sar|usd|eur|aed)(?![a-z])|ج\.م\.?|جم|جنيها?|ر\.س|ريال|درهم|دولار|\$|€)';

  static final _currencyAmount = RegExp('$_cur\\s*$_num|$_num\\s*$_cur');
  static final _verbAmount = RegExp(
    '(?:بمبلغ|مبلغ|بقيمه|قيمه|خصم|سحب|شراء|دفع|سداد|اضافه|ايداع|استلام|ارسال|amount of|transaction of|received|sent|transferred|spent|paid|withdrawn)'
    '\\s*:?\\s*$_num(?![\\d.,]*\\s*%)',
  );
  static final _balance = RegExp(
    '(?:available bal(?:ance)?|avail\\.? bal(?:ance)?|balance|الرصيد المتاح|رصيدك المتاح|رصيدكم|الرصيد|المتاح|رصيد)'
    '[^\\d]{0,20}?$_num',
  );

  // A code being delivered, a failed attempt, or a request for money: an amount is
  // mentioned but nothing moved.
  static final _notATransaction = RegExp(
    r'(?:otp|code|passcode|رمز التحقق|كود التحقق|رمز التفعيل|كود التفعيل)\s*(?:is|هو)?\s*:?\s*\d{4,8}\b'
    r'|\b\d{4,8}\s*(?:is your|هو رمز|هو كود)'
    r'|declined|rejected|failed|unsuccessful|insufficient|مرفوض|رفض|فشل|لم تتم|تعذر|غير كاف'
    r'|payment request|طلب دفع|طلب تحويل|المبلغ المستحق|minimum due',
  );

  static final _refund = RegExp(r'refund|reversed|reversal|استرداد|مرتجع|رد مبلغ');
  static final _fromMine = RegExp(
    r'from your (?:account|card|wallet|acc)|from you\b|من حساب(?:كم|ك)|من بطاق(?:تكم|تك|ه)|من محفظ(?:تكم|تك)|منك',
  );
  static final _toMine = RegExp(
    r'to your (?:account|card|wallet|acc)|(?:ل|الي |في )حساب(?:كم|ك)|(?:ل|الي |في )محفظ(?:تكم|تك)|(?:ل|الي )بطاق(?:تكم|تك)',
  );
  static final _outVerb = RegExp(
    r'received by|has received|\bsent\b|\bpaid\b|\bspent\b|debited|deducted|charged|purchase|withdraw'
    r'|transferred to|transfer to|payment (?:of|to|at)|successful transaction|transaction of|\bpos\b|\batm\b'
    r'|خصم|سحب|شراء|مشتريات|ارسال|ارسلت|تحويل الي|تحويل صادر|حواله صادره|سداد|دفع',
  );
  static final _inVerb = RegExp(
    r'\breceived\b|credited|deposit|salary|inward|added to'
    r'|اضافه|ايداع|استلام|استلمت|تحويل وارد|حواله وارده|راتب',
  );
  static final _card = RegExp(r'card|بطاق');
  static final _instaPay = RegExp(r'instapay|\bipn\b|تحويل لحظي|استلام نقود|ارسال نقود');
  static final _transfer = RegExp(r'transfer|تحويل|حواله|\bsent\b|ارسال');

  /// Whether money left or arrived, or null when the text describes no movement.
  ///
  /// "From your account" / "to your account" settle it. Otherwise the first verb
  /// does, since messages lead with what happened; a tie goes to spending.
  static TransactionKind? _direction(String text) {
    if (_refund.hasMatch(text)) return TransactionKind.income;

    final fromMine = _fromMine.hasMatch(text);
    final toMine = _toMine.hasMatch(text);
    if (fromMine != toMine) {
      return fromMine ? TransactionKind.expense : TransactionKind.income;
    }

    final out = _outVerb.firstMatch(text)?.start;
    final incoming = _inVerb.firstMatch(text)?.start;
    if (out == null && incoming == null) {
      return _card.hasMatch(text) ? TransactionKind.expense : null;
    }
    if (incoming == null) return TransactionKind.expense;
    if (out == null) return TransactionKind.income;
    return out <= incoming ? TransactionKind.expense : TransactionKind.income;
  }

  static String _currency(String text, String original) {
    if (RegExp(r'(?<![a-z])sar(?![a-z])|ر\.س|ريال').hasMatch(text)) return 'SAR';
    if (RegExp(r'(?<![a-z])usd(?![a-z])|dollar|دولار').hasMatch(text) || original.contains(r'$')) return 'USD';
    if (RegExp(r'(?<![a-z])eur(?![a-z])|يورو').hasMatch(text) || original.contains('€')) return 'EUR';
    if (RegExp(r'(?<![a-z])aed(?![a-z])|درهم').hasMatch(text)) return 'AED';
    return 'EGP';
  }

  static double? _amount(String text, RegExpMatch? balance) {
    bool insideBalance(RegExpMatch m) =>
        balance != null && m.start >= balance.start && m.start < balance.end;

    for (final pattern in [_currencyAmount, _verbAmount]) {
      for (final m in pattern.allMatches(text)) {
        if (insideBalance(m)) continue;
        final raw = (m.group(1) ?? (m.groupCount > 1 ? m.group(2) : null))?.replaceAll(',', '');
        final value = double.tryParse(raw ?? '');
        if (value != null && value > 0) return value;
      }
    }
    return null;
  }

  static final _number = RegExp(_num);
  static final _notLetters = RegExp(r'[^\p{L}]+', unicode: true);

  /// The words of a message without its numbers, which is what stays the same
  /// from one message of a kind to the next.
  static Set<String> words(String text) => _fold(normalizeDigits(text))
      .split(_notLetters)
      .where((word) => word.length > 1)
      .toSet();

  static List<double> _numbers(String text) => [
        for (final m in _number.allMatches(text))
          double.tryParse(m.group(1)!.replaceAll(',', '')) ?? 0,
      ];

  /// Builds an example from a pasted message. [amount] is needed only when the
  /// amount cannot be found in the text; returns null if it still cannot.
  static SmsExample? buildExample(String body, TransactionKind kind, {double? amount}) {
    final text = _fold(normalizeDigits(body));
    final value = amount ?? _amount(text, _balance.firstMatch(text));
    if (value == null) return null;
    final index = _numbers(text).indexWhere((n) => (n - value).abs() < 0.005);
    if (index < 0) return null;
    return SmsExample(body: body.trim(), kind: kind, amount: value, amountIndex: index);
  }

  static SmsExample? _matchExample(String text, List<SmsExample> examples) {
    if (examples.isEmpty) return null;
    final mine = words(text);
    SmsExample? best;
    var bestScore = 0.6;
    for (final example in examples) {
      final theirs = words(example.body);
      if (theirs.isEmpty) continue;
      final score = 2 * mine.intersection(theirs).length / (mine.length + theirs.length);
      if (score >= bestScore) {
        best = example;
        bestScore = score;
      }
    }
    return best;
  }

  /// Parses a bank SMS or InstaPay notification, or returns null when it is not a
  /// completed movement of money.
  static ParsedBankTransaction? parse(
    String sender,
    String body, [
    DateTime? messageDate,
    List<SmsExample> examples = const [],
  ]) {
    final normalized = normalizeDigits(body);
    final lower = _fold(normalized);
    final received = messageDate ?? DateTime.now();
    var date = received;

    final example = _matchExample(lower, examples);
    if (example == null && _notATransaction.hasMatch(lower)) return null;

    final kind = example?.kind ?? _direction(lower);
    if (kind == null) return null;

    final balanceMatch = _balance.firstMatch(lower);
    double? extractedAmount;
    if (example != null) {
      final numbers = _numbers(lower);
      if (example.amountIndex < numbers.length && numbers[example.amountIndex] > 0) {
        extractedAmount = numbers[example.amountIndex];
      }
    }
    extractedAmount ??= _amount(lower, balanceMatch);
    if (extractedAmount == null) return null;

    final detectedCurrency = _currency(lower, normalized);

    String? availableBalance;
    final balanceVal = double.tryParse(balanceMatch?.group(1)?.replaceAll(',', '') ?? '');
    if (balanceVal != null) availableBalance = '$balanceVal $detectedCurrency';

    final isInstaPay = _instaPay.hasMatch(lower) || sender.toLowerCase().contains('instapay');
    final SmsCategoryType categoryType;
    if (isInstaPay) {
      categoryType = kind == TransactionKind.income
          ? SmsCategoryType.instaPayReceived
          : SmsCategoryType.instaPaySent;
    } else if (kind == TransactionKind.expense && !_transfer.hasMatch(lower)) {
      categoryType = SmsCategoryType.purchased;
    } else {
      categoryType = SmsCategoryType.other;
    }

    // Extract Date & Time from Message Body ─────────────────────────────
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

    // Extract Card or Account ───────────────────────────────────────────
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

    // Extract Reference Number ──────────────────────────────────────────
    String? referenceNumber;
    final refMatch = RegExp(
      r'(?:رقم مرجعي|الرقم المرجعي|مرجعي|Ref#?|Reference#?)\s*:?\s*([a-zA-Z0-9]+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (refMatch != null) {
      referenceNumber = 'Ref# ${refMatch.group(1)}';
    }

    // Extract Merchant / Beneficiary / Sender / ATM ────────────────────
    String? merchant;

    // InstaPay Address (e.g. "heba.abdo80@instapay")
    final ipaMatch = RegExp(r'([a-zA-Z0-9._-]+@instapay)', caseSensitive: false).firstMatch(normalized);
    if (ipaMatch != null) {
      merchant = ipaMatch.group(1);
    }

    // ATM or Merchant after "عند" or "لدى" or "@" or "من صراف آلي" / "من ماكينة"
    if (merchant == null) {
      final atMatch = RegExp(
        r'(?:عند|لدى|@|من ماكينة|ماكينة|من صراف آلي|صراف آلي)\s*([A-Za-z0-9\u0600-\u06FF\s_-]+?)(?=(?:\s+|\s*,\s*)(?:يوم|بتاريخ|الساعة|المتاح|your available|bal|for lost|للمزيد)|\s*$)',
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
