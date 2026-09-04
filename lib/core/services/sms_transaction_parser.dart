import '../constants/app_enums.dart';

/// Represents a parsed transaction extracted from a bank SMS.
class ParsedBankTransaction {
  const ParsedBankTransaction({
    required this.amount,
    required this.currency,
    required this.kind,
    required this.date,
    required this.rawSender,
    required this.rawBody,
    this.merchant,
  });

  final double amount;
  final String currency;
  final TransactionKind kind;
  final DateTime date;
  final String rawSender;
  final String rawBody;
  final String? merchant;

  String get displayTitle {
    if (merchant != null && merchant!.trim().isNotEmpty) {
      return merchant!.trim();
    }
    return kind == TransactionKind.expense ? 'مصروف بنكي' : 'دخل بنكي';
  }
}

/// High-precision parser for extracting financial transaction data from bank SMS.
abstract final class SmsTransactionParser {
  /// Amount patterns prioritizing transaction amounts over balances.
  static final List<RegExp> _amountPatterns = [
    // Matches transaction of EGP 241.50 / with amount of EGP 5000.00
    RegExp(
      r'(?:transaction of|amount of|مبلغ|بقيمة|بمبلغ)\s*(?:EGP|LE|SAR|USD|EUR|AED|ج\.م|ر\.س)?\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    ),
    // Matches: EGP 250.00 / SAR 100.50 / USD 50
    RegExp(
      r'(?:EGP|LE|SAR|USD|EUR|AED|QAR|KWD|BHD|OMR)\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    ),
    // Matches: 250.00 EGP / 100.50 SAR
    RegExp(
      r'([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)\s*(?:EGP|LE|SAR|USD|EUR|AED|QAR|KWD|BHD|OMR)',
      caseSensitive: false,
    ),
    // Matches Arabic: بمبلغ 250.00 ج.م / بقيمة 120 ر.س / 500.00 جنيه
    RegExp(
      r'(?:مبلغ|بقيمة|بمبلغ|قيمة)?\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)\s*(?:ج\.م|جم|جنيه|ر\.س|ريال|درهم|دولار|يورو)',
      caseSensitive: false,
    ),
    // Matches Arabic reverse: 250.00 ج.م
    RegExp(
      r'(?:ج\.م|جم|جنيه|ر\.س|ريال|درهم|دولار|يورو)\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    ),
  ];

  /// Keywords indicating an expense (debit, purchase, withdrawal, transfer sent).
  static const List<String> _expenseKeywords = [
    'transfer sent',
    'ipn transfer sent',
    'debit card',
    'successful transaction',
    'سحب',
    'شراء',
    'خصم',
    'دفع',
    'مشتريات',
    'تحويل إلى',
    'تحويل صادر',
    'سداد',
    'فواتير',
    'حوالة صادرة',
    'purchase',
    'debited',
    'spent',
    'withdrawn',
    'payment',
    'paid',
    'transferred to',
    'sent with amount',
    'sent to',
    'pos purchase',
    'atm',
  ];

  /// Keywords indicating income (deposit, credit, refund, salary, transfer received).
  static const List<String> _incomeKeywords = [
    'transfer received',
    'ipn transfer received',
    'إيداع',
    'ايداع',
    'إضافة',
    'اضافة',
    'تحويل وارد',
    'تم استلام',
    'استلام',
    'راتب',
    'حوالة واردة',
    'مكافأة',
    'استرداد',
    'credited',
    'deposited',
    'received',
    'salary',
    'refund',
    'inward transfer',
    'transferred to your account',
    'added to your account',
  ];

  /// Parses a bank SMS text into a [ParsedBankTransaction] or returns null if not financial.
  static ParsedBankTransaction? parse(String sender, String body, [DateTime? messageDate]) {
    final lower = body.toLowerCase();
    var date = messageDate ?? DateTime.now();

    // 1. Determine transaction kind
    var kind = TransactionKind.expense;
    var foundKind = false;

    // Check income first (e.g. IPN transfer received, credited, etc.)
    for (final kw in _incomeKeywords) {
      if (lower.contains(kw.toLowerCase())) {
        kind = TransactionKind.income;
        foundKind = true;
        break;
      }
    }

    if (!foundKind) {
      for (final kw in _expenseKeywords) {
        if (lower.contains(kw.toLowerCase())) {
          kind = TransactionKind.expense;
          foundKind = true;
          break;
        }
      }
    }

    // 2. Extract Amount and Currency
    double? extractedAmount;
    var detectedCurrency = 'EGP';

    for (final pattern in _amountPatterns) {
      final match = pattern.firstMatch(body);
      if (match != null && match.groupCount >= 1) {
        final amountStr = match.group(1)?.replaceAll(',', '');
        if (amountStr != null) {
          final val = double.tryParse(amountStr);
          if (val != null && val > 0) {
            extractedAmount = val;

            // Detect Currency
            if (lower.contains('sar') || lower.contains('ر.س') || lower.contains('ريال')) {
              detectedCurrency = 'SAR';
            } else if (lower.contains('usd') || lower.contains('dollar') || lower.contains('دولار') || body.contains(r'$')) {
              detectedCurrency = 'USD';
            } else if (lower.contains('eur') || lower.contains('يورو') || body.contains('€')) {
              detectedCurrency = 'EUR';
            } else if (lower.contains('aed') || lower.contains('درهم')) {
              detectedCurrency = 'AED';
            } else {
              detectedCurrency = 'EGP';
            }
            break;
          }
        }
      }
    }

    // If no amount found, it's not a financial transaction (e.g. OTP)
    if (extractedAmount == null) {
      return null;
    }

    // 3. Extract Date & Time from message body if present (e.g., "on 01/09 at 02:22 AM")
    final dateTimePattern = RegExp(
      r'on\s+([0-9]{1,2}/[0-9]{1,2}(?:/[0-9]{2,4})?)\s+at\s+([0-9]{1,2}:[0-9]{1,2}(?:\s*(?:AM|PM|am|pm))?)',
      caseSensitive: false,
    );
    final dtMatch = dateTimePattern.firstMatch(body);
    if (dtMatch != null && dtMatch.groupCount >= 2) {
      try {
        final dateParts = dtMatch.group(1)!.split('/');
        final day = int.parse(dateParts[0]);
        final month = int.parse(dateParts[1]);
        final year = dateParts.length > 2 ? int.parse(dateParts[2]) : date.year;

        final timeStr = dtMatch.group(2)!.trim();
        final isPm = timeStr.toUpperCase().contains('PM');
        final isAm = timeStr.toUpperCase().contains('AM');
        final timeOnly = timeStr.replaceAll(RegExp(r'[A-Za-z\s]'), '');
        final timeParts = timeOnly.split(':');
        var hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);

        if (isPm && hour < 12) hour += 12;
        if (isAm && hour == 12) hour = 0;

        date = DateTime(year < 100 ? 2000 + year : year, month, day, hour, minute);
      } catch (_) {
        // Fallback to message received date
      }
    }

    // 4. Extract Merchant / Description
    String? merchant;

    // Check for IPN / InstaPay transfers
    if (lower.contains('ipn transfer received')) {
      final accountMatch = RegExp(r'on\s+([0-9]{4})').firstMatch(body);
      final acc = accountMatch != null ? ' (${accountMatch.group(1)})' : '';
      merchant = 'تحويل InstaPay وارد$acc';
    } else if (lower.contains('ipn transfer sent')) {
      final accountMatch = RegExp(r'from\s+([0-9]{4})').firstMatch(body);
      final acc = accountMatch != null ? ' (${accountMatch.group(1)})' : '';
      merchant = 'تحويل InstaPay صادر$acc';
    }

    // Pattern for @Merchant (e.g. @KH GOMLA MARKETELHARAM S,your available bal)
    if (merchant == null) {
      final atMerchant = RegExp(r'@\s*([^,\n\r]+?)(?:,your available|,\s*your bal|\s+your available|\s+bal|$)');
      final atMatch = atMerchant.firstMatch(body);
      if (atMatch != null && atMatch.groupCount >= 1) {
        merchant = atMatch.group(1)?.trim();
      }
    }

    // Pattern for Arabic: لدى X أو في X
    if (merchant == null) {
      final merchantAr = RegExp(r'(?:لدى|من|في متجر|إلى)\s+([^\.,\n\r]+?)(?:\s+بتاريخ|\s+في\s+\d|\s+الرصيد|\s+المتبقي|\s+ببطاقة|$)');
      final mMatchAr = merchantAr.firstMatch(body);
      if (mMatchAr != null && mMatchAr.groupCount >= 1) {
        merchant = mMatchAr.group(1)?.trim();
      }
    }

    // Pattern for English: at X / to X
    if (merchant == null) {
      final merchantEn = RegExp(r'(?:at|to|merchant)\s+([^\.,\n\r]+?)(?:\s+on\s+\d|\s+balance|\s+ending|\s+using|$)', caseSensitive: false);
      final mMatchEn = merchantEn.firstMatch(body);
      if (mMatchEn != null && mMatchEn.groupCount >= 1) {
        merchant = mMatchEn.group(1)?.trim();
      }
    }

    // Fallback: If no merchant found, derive title from sender or kind
    if (merchant == null || merchant.length > 50) {
      merchant = sender.isNotEmpty ? sender : (kind == TransactionKind.expense ? 'مصروف بنكي' : 'دخل بنكي');
    }

    return ParsedBankTransaction(
      amount: extractedAmount,
      currency: detectedCurrency,
      kind: kind,
      date: date,
      rawSender: sender,
      rawBody: body,
      merchant: merchant,
    );
  }
}
