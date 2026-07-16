import 'package:flutter/material.dart';

/// Centralized color palette for KAM app.
/// Never use [Colors.*] directly — always use [AppColors.*].
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);       // Vibrant violet
  static const Color primaryLight = Color(0xFF9C8FFF);
  static const Color primaryDark = Color(0xFF4B44CC);
  static const Color secondary = Color(0xFF00D4AA);     // Teal accent
  static const Color secondaryLight = Color(0xFF4DFFCF);
  static const Color secondaryDark = Color(0xFF009B7C);

  // ── Semantic ────────────────────────────────────────────────────────────
  static const Color income = Color(0xFF00C896);        // Green
  static const Color expense = Color(0xFFFF5F7E);       // Coral red
  static const Color savings = Color(0xFFFFB443);       // Amber
  static const Color neutral = Color(0xFF8A94A6);

  // ── Status ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00C896);
  static const Color warning = Color(0xFFFFB443);
  static const Color error = Color(0xFFFF5F7E);
  static const Color info = Color(0xFF4DA6FF);

  // ── Dark Surface Palette (primary) ──────────────────────────────────────
  static const Color darkBackground = Color(0xFF0D0F14);
  static const Color darkSurface = Color(0xFF161B26);
  static const Color darkSurface2 = Color(0xFF1E2535);
  static const Color darkSurface3 = Color(0xFF252D40);
  static const Color darkBorder = Color(0xFF2A3347);
  static const Color darkBorderLight = Color(0xFF3D4D68);

  // ── Light Surface Palette ────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF4F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFF0F2F8);
  static const Color lightSurface3 = Color(0xFFE8ECF5);
  static const Color lightBorder = Color(0xFFDDE2EE);
  static const Color lightBorderLight = Color(0xFFEBEFF7);

  // ── Text ────────────────────────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF0F4FF);
  static const Color darkTextSecondary = Color(0xFF8A94A6);
  static const Color darkTextHint = Color(0xFF4D5A73);

  static const Color lightTextPrimary = Color(0xFF0D1726);
  static const Color lightTextSecondary = Color(0xFF4D5A73);
  static const Color lightTextHint = Color(0xFF8A94A6);

  // ── Category Colors ──────────────────────────────────────────────────────
  static const List<Color> categoryPalette = [
    Color(0xFF6C63FF), Color(0xFF00D4AA), Color(0xFFFF5F7E),
    Color(0xFFFFB443), Color(0xFF4DA6FF), Color(0xFFFF6B6B),
    Color(0xFF48CAE4), Color(0xFF9B5DE5), Color(0xFFF15BB5),
    Color(0xFF00BBF9), Color(0xFF00F5D4), Color(0xFFFEE440),
  ];

  // ── Gradient Pairs ───────────────────────────────────────────────────────
  static const List<Color> primaryGradient = [
    Color(0xFF6C63FF), Color(0xFF4B44CC),
  ];
  static const List<Color> incomeGradient = [
    Color(0xFF00D4AA), Color(0xFF009B7C),
  ];
  static const List<Color> expenseGradient = [
    Color(0xFFFF5F7E), Color(0xFFCC3D5C),
  ];
  static const List<Color> balanceGradient = [
    Color(0xFF6C63FF), Color(0xFF00D4AA),
  ];

  // ── Transparent variants ─────────────────────────────────────────────────
  static const Color primaryAlpha12 = Color(0x1F6C63FF);
  static const Color primaryAlpha20 = Color(0x336C63FF);
  static const Color incomeAlpha15 = Color(0x2600D4AA);
  static const Color expenseAlpha15 = Color(0x26FF5F7E);
  static const Color whiteAlpha8 = Color(0x14FFFFFF);
  static const Color whiteAlpha12 = Color(0x1FFFFFFF);
  static const Color whiteAlpha20 = Color(0x33FFFFFF);
  static const Color blackAlpha40 = Color(0x66000000);
}
