import 'package:intl/intl.dart';

/// Utility for formatting monetary amounts in KAM.
abstract final class CurrencyFormatter {
  /// Format [amount] with the given [currencyCode].
  /// Example: formatAmount(1500.50, 'EGP') → '1,500.50 ج.م'
  static String format(
    double amount, {
    String currencyCode = 'EGP',
    bool showSymbol = true,
    bool compact = false,
  }) {
    final symbol = _symbolFor(currencyCode);
    final isArabic = _isArabicSymbol(symbol);

    String formatted;
    if (compact && amount.abs() >= 1000) {
      formatted = _compact(amount);
    } else {
      final f = NumberFormat('#,##0.##', 'en_US');
      formatted = f.format(amount);
    }

    if (!showSymbol) return formatted;
    return isArabic ? '$formatted $symbol' : '$symbol $formatted';
  }

  /// Returns a signed format: +1,500.00 or -500.00
  static String formatSigned(double amount, {String currencyCode = 'EGP'}) {
    final prefix = amount >= 0 ? '+' : '';
    return '$prefix${format(amount, currencyCode: currencyCode)}';
  }

  static String _compact(double amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1e9) return '$sign${(abs / 1e9).toStringAsFixed(1)}B';
    if (abs >= 1e6) return '$sign${(abs / 1e6).toStringAsFixed(1)}M';
    if (abs >= 1e3) return '$sign${(abs / 1e3).toStringAsFixed(1)}K';
    return '$sign$abs';
  }

  static String _symbolFor(String code) {
    const symbols = {
      'EGP': 'ج.م',
      'USD': '\$',
      'EUR': '€',
      'SAR': 'ر.س',
      'AED': 'د.إ',
    };
    return symbols[code] ?? code;
  }

  static bool _isArabicSymbol(String symbol) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(symbol);
  }
}
