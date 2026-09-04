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
  /// Regular expressions matching currency and amount.
  static final List<RegExp> _amountPatterns = [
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
    // Generic fallback: amount after keyword like "amount: 500.00" / "مبلغ: 500"
    RegExp(
      r'(?:amount|مبلغ|بقيمة|بمبلغ)\s*[:=]?\s*([0-9]+(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    ),
  ];

  /// Keywords indicating an expense (debit, purchase, withdrawal).
  static const List<String> _expenseKeywords = [
    'سحب',
    'شراء',
    'خصم',
    'دفع',
    'مشتريات',
    'تحويل إلى',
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
    'sent to',
    'pos purchase',
    'atm',
  ];

  /// Keywords indicating income (deposit, credit, refund, salary).
  static const List<String> _incomeKeywords = [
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
    final date = messageDate ?? DateTime.now();

    // 1. Determine transaction kind
    var kind = TransactionKind.expense;
    var foundKind = false;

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

    // If no amount found, it's probably an OTP or informational SMS
    if (extractedAmount == null) {
      return null;
    }

    // 3. Extract Merchant / Description
    String? merchant;

    // Pattern for Arabic: لدى X أو في X
    final merchantAr = RegExp(r'(?:لدى|من|في متجر|إلى)\s+([^\.,\n\r]+?)(?:\s+بتاريخ|\s+في\s+\d|\s+الرصيد|\s+المتبقي|\s+ببطاقة|$)');
    final mMatchAr = merchantAr.firstMatch(body);
    if (mMatchAr != null && mMatchAr.groupCount >= 1) {
      merchant = mMatchAr.group(1)?.trim();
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
    if (merchant == null || merchant.length > 40) {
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
