import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'radius.dart';
import 'spacing.dart';
import 'text_styles.dart';

abstract final class AppTheme {
  static ThemeData build(KamPalette p) {
    final isDark = p.isDark;
    final brightness = isDark ? Brightness.dark : Brightness.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      primaryContainer: p.accentSoft,
      onPrimaryContainer: p.accent,
      secondary: p.income,
      onSecondary: isDark ? Colors.black : Colors.white,
      secondaryContainer: p.incomeSoft,
      onSecondaryContainer: p.income,
      tertiary: AppColors.warning,
      onTertiary: Colors.black,
      error: p.expense,
      onError: isDark ? Colors.black : Colors.white,
      errorContainer: p.expenseSoft,
      onErrorContainer: p.expense,
      surface: p.card,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.bg,
      surfaceContainerLow: p.surface2,
      surfaceContainer: p.surface2,
      surfaceContainerHigh: p.surface2,
      surfaceContainerHighest: p.surface2,
      outline: p.border,
      outlineVariant: p.divider,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: p.textPrimary,
      onInverseSurface: p.bg,
      inversePrimary: p.accent,
      surfaceTint: Colors.transparent,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: color, width: width),
        );

    final pillShape = const StadiumBorder();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [p],
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: p.bg,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: brightness,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
        titleTextStyle: AppTextStyles.headlineSmall.copyWith(
          color: p.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.glass,
        border: inputBorder(p.glassBorder),
        enabledBorder: inputBorder(p.glassBorder),
        focusedBorder: inputBorder(p.accent, 1.5),
        errorBorder: inputBorder(p.expense),
        focusedErrorBorder: inputBorder(p.expense, 1.5),
        labelStyle: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
        floatingLabelStyle: AppTextStyles.bodyMedium.copyWith(
          color: p.textSecondary,
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: p.textMuted),
        errorStyle: AppTextStyles.bodySmall.copyWith(color: p.expense),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        prefixIconColor: p.textSecondary,
        suffixIconColor: p.textSecondary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.textPrimary,
          foregroundColor: p.bg,
          elevation: 0,
          shape: pillShape,
          textStyle: AppTextStyles.buttonText,
          minimumSize: const Size(0, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.textPrimary,
          foregroundColor: p.bg,
          shape: pillShape,
          textStyle: AppTextStyles.buttonText,
          minimumSize: const Size(0, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          backgroundColor: p.glass,
          side: BorderSide(color: p.glassBorder),
          shape: pillShape,
          textStyle: AppTextStyles.labelLarge,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          shape: pillShape,
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.textPrimary,
        foregroundColor: p.bg,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const CircleBorder(),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.glass,
        selectedColor: p.accentSoft,
        checkmarkColor: p.accent,
        labelStyle: AppTextStyles.labelMedium.copyWith(color: p.textPrimary),
        side: BorderSide(color: p.glassBorder),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(color: p.border),
        ),
        titleTextStyle: AppTextStyles.headlineSmall.copyWith(
          color: p.textPrimary,
        ),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: p.textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        modalBackgroundColor: p.card,
        modalBarrierColor: p.overlay,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.bottomSheet,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.textPrimary,
        contentTextStyle: AppTextStyles.labelLarge.copyWith(color: p.bg),
        actionTextColor: p.bg,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        elevation: 0,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        titleTextStyle: AppTextStyles.titleMedium.copyWith(
          color: p.textPrimary,
        ),
        subtitleTextStyle: AppTextStyles.bodySmall.copyWith(
          color: p.textSecondary,
        ),
        iconColor: p.textSecondary,
      ),
      iconTheme: IconThemeData(
        color: p.textSecondary,
        size: AppSpacing.iconSize,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.bg : p.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.textPrimary
              : p.surface2,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : p.border,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.textPrimary,
        linearTrackColor: p.surface2,
        circularTrackColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.textPrimary,
        unselectedLabelColor: p.textSecondary,
        indicatorColor: p.textPrimary,
        dividerColor: Colors.transparent,
        labelStyle: AppTextStyles.labelLarge,
        unselectedLabelStyle: AppTextStyles.labelLarge,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.card,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.dialog),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: p.card,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.dialog),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: p.border),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge,
        displayMedium: AppTextStyles.displayMedium,
        displaySmall: AppTextStyles.displaySmall,
        headlineLarge: AppTextStyles.headlineLarge,
        headlineMedium: AppTextStyles.headlineMedium,
        headlineSmall: AppTextStyles.headlineSmall,
        titleLarge: AppTextStyles.titleLarge,
        titleMedium: AppTextStyles.titleMedium,
        titleSmall: AppTextStyles.titleSmall,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
        bodySmall: AppTextStyles.bodySmall,
        labelLarge: AppTextStyles.labelLarge,
        labelMedium: AppTextStyles.labelMedium,
        labelSmall: AppTextStyles.labelSmall,
      ).apply(bodyColor: p.textPrimary, displayColor: p.textPrimary),
    );
  }
}
