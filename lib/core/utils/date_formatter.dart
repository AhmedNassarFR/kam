import 'package:intl/intl.dart';

/// Utility for date/time formatting in KAM.
abstract final class DateFormatter {
  // ── Date formats ──────────────────────────────────────────────────────────

  /// e.g. "16 يوليو 2026" (Arabic) or "July 16, 2026"
  static String formatDate(DateTime date, {String locale = 'ar'}) {
    return DateFormat.yMMMMd(locale).format(date);
  }

  /// e.g. "16/07/2026"
  static String formatShort(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// e.g. "Today", "Yesterday", or "16 Jul"
  static String formatRelative(DateTime date, {String locale = 'ar'}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return locale == 'ar' ? 'اليوم' : 'Today';
    if (d == today.subtract(const Duration(days: 1))) {
      return locale == 'ar' ? 'أمس' : 'Yesterday';
    }
    if (today.difference(d).inDays < 7) {
      return DateFormat(locale == 'ar' ? 'EEEE' : 'EEEE', locale).format(date);
    }
    return DateFormat('dd MMM', locale).format(date);
  }

  /// e.g. "07:30 م" or "07:30 PM"
  static String formatTime(DateTime date, {String locale = 'ar'}) {
    return DateFormat.jm(locale).format(date);
  }

  /// e.g. "يوليو 2026"
  static String formatMonth(DateTime date, {String locale = 'ar'}) {
    return DateFormat.yMMMM(locale).format(date);
  }

  /// e.g. "2026"
  static String formatYear(DateTime date) {
    return DateFormat.y().format(date);
  }

  /// e.g. "الأربعاء، 16 يوليو 2026 - 07:30 م"
  static String formatFull(DateTime date, {String locale = 'ar'}) {
    return DateFormat('EEEE، d MMMM y - h:mm a', locale).format(date);
  }

  // ── Period labels ─────────────────────────────────────────────────────────
  static String formatDateRange(
    DateTime start,
    DateTime end, {
    String locale = 'ar',
  }) {
    final s = DateFormat('dd MMM', locale).format(start);
    final e = DateFormat('dd MMM yyyy', locale).format(end);
    return '$s – $e';
  }
}
