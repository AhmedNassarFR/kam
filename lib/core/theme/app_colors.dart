import 'package:flutter/material.dart';

/// Colours that mean the same thing in both themes.
abstract final class AppColors {
  static const Color income = Color(0xFF12B886);
  static const Color expense = Color(0xFFEF5A5F);
  static const Color success = income;
  static const Color error = expense;
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  static const List<Color> categoryPalette = [
    Color(0xFF6366F1),
    Color(0xFF12B886),
    Color(0xFFEF5A5F),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFEC4899),
    Color(0xFF06B6D4),
    Color(0xFF8B5CF6),
    Color(0xFFF97316),
    Color(0xFF0EA5E9),
    Color(0xFF14B8A6),
    Color(0xFFEAB308),
  ];
}

/// The per-theme palette: neutral greys, one accent, and translucent "glass"
/// surfaces that sit on the gradient drawn by AppScaffold.
@immutable
class KamPalette extends ThemeExtension<KamPalette> {
  const KamPalette({
    required this.bg,
    required this.card,
    required this.surface2,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
    required this.glass,
    required this.glassStrong,
    required this.glassBorder,
    required this.bar,
    required this.overlay,
    required this.gradient,
    required this.glow,
  });

  final Color bg;
  final Color card;
  final Color surface2;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;
  final Color glass;
  final Color glassStrong;
  final Color glassBorder;
  final Color bar;
  final Color overlay;
  final List<Color> gradient;
  final Color glow;

  static const light = KamPalette(
    bg: Color(0xFFF5F6F8),
    card: Color(0xFFFFFFFF),
    surface2: Color(0xFFEEF0F4),
    border: Color(0xFFE3E6EC),
    divider: Color(0xFFECEEF2),
    textPrimary: Color(0xFF12151C),
    textSecondary: Color(0xFF5B6372),
    textMuted: Color(0xFF8D94A1),
    accent: Color(0xFF4F46E5),
    accentSoft: Color(0x1A4F46E5),
    onAccent: Color(0xFFFFFFFF),
    income: Color(0xFF0E9F6E),
    incomeSoft: Color(0xFFE7F7F0),
    expense: Color(0xFFE5484D),
    expenseSoft: Color(0xFFFDECEC),
    glass: Color(0xA8FFFFFF),
    glassStrong: Color(0xDBFFFFFF),
    glassBorder: Color(0xF2FFFFFF),
    bar: Color(0xF0FFFFFF),
    overlay: Color(0x80080A0F),
    gradient: [Color(0xFFF5F6F8), Color(0xFFF2F3F5), Color(0xFFEAECEF)],
    glow: Color(0x2E4F46E5),
  );

  // Dark: soft charcoal surfaces rather than black.
  static const dark = KamPalette(
    bg: Color(0xFF121316),
    card: Color(0xFF1A1B1F),
    surface2: Color(0xFF222328),
    border: Color(0xFF2E3036),
    divider: Color(0xFF25262B),
    textPrimary: Color(0xFFF2F2F4),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF74747C),
    accent: Color(0xFF8B8DF8),
    accentSoft: Color(0x2E8B8DF8),
    onAccent: Color(0xFF000000),
    income: Color(0xFF34D399),
    incomeSoft: Color(0xFF12291F),
    expense: Color(0xFFF87171),
    expenseSoft: Color(0xFF321617),
    glass: Color(0x0DFFFFFF),
    glassStrong: Color(0x16FFFFFF),
    glassBorder: Color(0x1AFFFFFF),
    bar: Color(0xF01A1B1F),
    overlay: Color(0xA6000000),
    gradient: [Color(0xFF121316), Color(0xFF121316), Color(0xFF17181C)],
    glow: Color(0x338B8DF8),
  );

  // AMOLED: true black, surfaces lifted only slightly above it.
  static const amoled = KamPalette(
    bg: Color(0xFF000000),
    card: Color(0xFF0C0C0E),
    surface2: Color(0xFF161619),
    border: Color(0xFF232327),
    divider: Color(0xFF18181B),
    textPrimary: Color(0xFFF2F2F4),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF6B6B73),
    accent: Color(0xFF8B8DF8),
    accentSoft: Color(0x2E8B8DF8),
    onAccent: Color(0xFF000000),
    income: Color(0xFF34D399),
    incomeSoft: Color(0xFF0A2219),
    expense: Color(0xFFF87171),
    expenseSoft: Color(0xFF2A0F10),
    glass: Color(0x0BFFFFFF),
    glassStrong: Color(0x13FFFFFF),
    glassBorder: Color(0x17FFFFFF),
    bar: Color(0xF00C0C0E),
    overlay: Color(0xB8000000),
    gradient: [Color(0xFF000000), Color(0xFF000000), Color(0xFF060607)],
    glow: Color(0x338B8DF8),
  );

  bool get isDark => bg.computeLuminance() < 0.5;

  /// The palette with the user's accent, glass strength and glow applied.
  /// [accent] null keeps the app monochrome: highlights in the text colour.
  KamPalette styled({
    required Color? accent,
    required Color onAccent,
    required double glassStrength,
    required bool glow,
  }) {
    Color scaled(Color c) =>
        c.withValues(alpha: (c.a * glassStrength).clamp(0.0, 1.0));
    final color = accent ?? textPrimary;
    final neutralGlow = isDark
        ? const Color(0xFF1A1A1F)
        : const Color(0xFFE0E2E7);

    return KamPalette(
      bg: bg,
      card: card,
      surface2: surface2,
      border: border,
      divider: divider,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textMuted: textMuted,
      accent: color,
      accentSoft: accent == null
          ? surface2
          : color.withValues(alpha: isDark ? 0.18 : 0.10),
      onAccent: accent == null ? bg : onAccent,
      income: income,
      incomeSoft: incomeSoft,
      expense: expense,
      expenseSoft: expenseSoft,
      glass: scaled(glass),
      glassStrong: scaled(glassStrong),
      glassBorder: scaled(glassBorder),
      bar: bar,
      overlay: overlay,
      gradient: gradient,
      glow: !glow
          ? bg.withValues(alpha: 0)
          : accent == null
          ? neutralGlow
          : color.withValues(alpha: isDark ? 0.20 : 0.18),
    );
  }

  @override
  KamPalette copyWith() => this;

  @override
  KamPalette lerp(ThemeExtension<KamPalette>? other, double t) {
    if (other is! KamPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension KamPaletteContext on BuildContext {
  KamPalette get kam => Theme.of(this).extension<KamPalette>()!;
}
