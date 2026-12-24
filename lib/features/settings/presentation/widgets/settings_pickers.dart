import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/appearance.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/settings_provider.dart';

/// A sheet of mutually exclusive options. Tapping one applies it and closes,
/// so there is nothing left to confirm.
class _OptionsSheet<T> extends StatelessWidget {
  const _OptionsSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.description,
  });

  final String title;
  final String? description;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return AppSheet(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (description != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                description!,
                style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
              ),
            ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final (value, label) = options[index];
                final isSelected = value == selected;
                return ListTile(
                  title: Text(
                    label,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: p.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_rounded, color: p.textPrimary)
                      : null,
                  onTap: () {
                    onSelected(value);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CurrencyPickerSheet extends ConsumerWidget {
  const CurrencyPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _OptionsSheet<String>(
      title: l10n.selectDefaultCurrency,
      selected: ref.watch(settingsNotifierProvider).currency,
      options: [
        ('EGP', '${l10n.currencySymbol} (EGP)'),
        for (final code in const ['USD', 'EUR', 'SAR', 'AED', 'KWD'])
          (code, code),
      ],
      onSelected: ref.read(settingsNotifierProvider.notifier).updateCurrency,
    );
  }
}

/// System, light, dark (charcoal) or AMOLED (true black).
class AppearanceModeSheet extends ConsumerWidget {
  const AppearanceModeSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mode = ref.watch(settingsNotifierProvider).themeMode;
    final amoled = ref.watch(appearanceProvider).amoled;

    return _OptionsSheet<(AppThemeMode, bool)>(
      title: l10n.appearanceMode,
      selected: (mode, mode == AppThemeMode.dark && amoled),
      options: [
        ((AppThemeMode.system, false), l10n.system),
        ((AppThemeMode.light, false), l10n.light),
        ((AppThemeMode.dark, false), l10n.dark),
        ((AppThemeMode.dark, true), l10n.amoled),
      ],
      onSelected: (choice) {
        ref.read(settingsNotifierProvider.notifier).updateTheme(choice.$1);
        // System keeps whichever dark the user last picked.
        if (choice.$1 == AppThemeMode.dark) {
          ref
              .read(appearanceProvider.notifier)
              .update((a) => a.copyWith(amoled: choice.$2));
        }
      },
    );
  }
}

class LanguagePickerSheet extends ConsumerWidget {
  const LanguagePickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _OptionsSheet<AppLanguage>(
      title: l10n.selectAppLanguage,
      selected: ref.watch(settingsNotifierProvider).language,
      options: [
        (AppLanguage.arabic, l10n.arabic),
        (AppLanguage.english, l10n.english),
      ],
      onSelected: ref.read(settingsNotifierProvider.notifier).updateLanguage,
    );
  }
}

class FirstDayPickerSheet extends ConsumerWidget {
  const FirstDayPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: _OptionsSheet<int>(
        title: l10n.firstDayOfMonth,
        description: l10n.firstDayOfMonthDesc,
        selected: ref.watch(settingsNotifierProvider).firstDayOfMonth,
        options: [
          for (var day = 1; day <= 28; day++) (day, l10n.dayOfMonth(day)),
        ],
        onSelected: ref.read(settingsNotifierProvider.notifier).updateFirstDay,
      ),
    );
  }
}
