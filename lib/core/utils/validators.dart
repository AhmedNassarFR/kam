import '../../l10n/generated/app_localizations.dart';

/// Field validators for KAM forms.
abstract final class AppValidators {
  static String? required(String? value, {String fieldName = ''}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName.isNotEmpty ? '$fieldName is required' : null;
    }
    return null;
  }

  static String? amount(String? value, {AppLocalizations? l10n}) {
    final t = l10n;
    if (value == null || value.trim().isEmpty) return t?.amountRequired;
    final cleaned = value.replaceAll(',', '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null) return t?.enterValidNumber;
    if (parsed <= 0) return t?.amountMustBePositive;
    if (parsed > 999999999) return t?.amountTooLarge;
    return null;
  }

  static String? title(String? value, {AppLocalizations? l10n}) {
    final t = l10n;
    if (value == null || value.trim().isEmpty) return t?.titleRequired;
    if (value.trim().length > 100) return t?.titleTooLong;
    return null;
  }

  static String? description(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.isEmpty) return null;
    if (value.length > 500) return l10n?.descriptionTooLong;
    return null;
  }

  static String? email(String? value, {AppLocalizations? l10n}) {
    final t = l10n;
    if (value == null || value.trim().isEmpty) return t?.emailRequired;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) return t?.emailInvalid;
    return null;
  }

  static String? currency(String? value, {AppLocalizations? l10n}) {
    const valid = {'EGP', 'USD', 'EUR', 'SAR', 'AED'};
    if (value == null || value.trim().isEmpty) return l10n?.selectCurrency;
    if (!valid.contains(value.trim().toUpperCase())) return l10n?.unknownCurrency;
    return null;
  }

  static double? parseAmount(String value) {
    final cleaned = value.replaceAll(',', '').trim();
    return double.tryParse(cleaned);
  }
}
