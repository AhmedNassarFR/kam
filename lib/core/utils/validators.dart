/// Field validators for KAM forms.
abstract final class AppValidators {
  /// Required text field — must not be empty or whitespace only.
  static String? required(String? value, {String fieldName = 'الحقل'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    return null;
  }

  /// Amount must be a positive number.
  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) return 'المبلغ مطلوب';
    final cleaned = value.replaceAll(',', '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null) return 'أدخل رقماً صحيحاً';
    if (parsed <= 0) return 'يجب أن يكون المبلغ أكبر من صفر';
    if (parsed > 999999999) return 'المبلغ كبير جداً';
    return null;
  }

  /// Title: required, max 100 chars.
  static String? title(String? value) {
    final req = required(value, fieldName: 'العنوان');
    if (req != null) return req;
    if (value!.trim().length > 100) return 'العنوان طويل جداً (الحد 100 حرف)';
    return null;
  }

  /// Description: optional, max 500 chars.
  static String? description(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length > 500) return 'الوصف طويل جداً (الحد 500 حرف)';
    return null;
  }

  /// Email: basic format check.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) return 'بريد إلكتروني غير صالح';
    return null;
  }

  /// Currency code: must be a recognized code.
  static String? currency(String? value) {
    const valid = {'EGP', 'USD', 'EUR', 'SAR', 'AED'};
    if (value == null || value.trim().isEmpty) return 'اختر العملة';
    if (!valid.contains(value.trim().toUpperCase())) return 'عملة غير معروفة';
    return null;
  }

  /// Parse amount string to double, stripping commas.
  static double? parseAmount(String value) {
    final cleaned = value.replaceAll(',', '').trim();
    return double.tryParse(cleaned);
  }
}
