import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../providers/settings_provider.dart';

/// Bottom sheet to select currency.
class CurrencyPickerSheet extends ConsumerWidget {
  const CurrencyPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final currentCurrency = ref.watch(settingsNotifierProvider).currency;

    final currencies = [
      ('EGP', '${localizations.currencySymbol} (EGP)'),
      ('USD', 'USD'),
      ('EUR', 'EUR'),
      ('SAR', 'SAR'),
      ('AED', 'AED'),
      ('KWD', 'KWD'),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  localizations.selectDefaultCurrency,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ...currencies.map((currency) {
              final code = currency.$1;
              final label = currency.$2;
              final isSelected = code == currentCurrency;

              return ListTile(
                trailing: isSelected
                    ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                    : null,
                title: Text(label, textAlign: TextAlign.right),
                onTap: () {
                  ref.read(settingsNotifierProvider.notifier).updateCurrency(code);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet to select App Theme.
class ThemePickerSheet extends ConsumerWidget {
  const ThemePickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final currentTheme = ref.watch(settingsNotifierProvider).themeMode;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  localizations.selectAppTheme,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              trailing: currentTheme == AppThemeMode.light
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: Text(localizations.lightTheme, textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateTheme(AppThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              trailing: currentTheme == AppThemeMode.dark
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: Text(localizations.darkThemeDefault, textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateTheme(AppThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              trailing: currentTheme == AppThemeMode.system
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: Text(localizations.systemTheme, textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateTheme(AppThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet to select Language.
class LanguagePickerSheet extends ConsumerWidget {
  const LanguagePickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final currentLang = ref.watch(settingsNotifierProvider).language;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  localizations.selectAppLanguage,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              trailing: currentLang == AppLanguage.arabic
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: Text(localizations.arabic, textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateLanguage(AppLanguage.arabic);
                Navigator.pop(context);
              },
            ),
            ListTile(
              trailing: currentLang == AppLanguage.english
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: Text(localizations.english, textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateLanguage(AppLanguage.english);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet to select start day of financial month.
class FirstDayPickerSheet extends ConsumerWidget {
  const FirstDayPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final currentDay = ref.watch(settingsNotifierProvider).firstDayOfMonth;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  localizations.firstDayOfMonth,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              localizations.firstDayOfMonthDesc,
              style: AppTextStyles.labelSmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 250,
              child: ListView.builder(
                itemCount: 28,
                itemBuilder: (context, index) {
                  final day = index + 1;
                  final isSelected = day == currentDay;

                  return ListTile(
                    trailing: isSelected
                        ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                        : null,
                    title: Text(localizations.dayOfMonth(day), textAlign: TextAlign.right),
                    onTap: () {
                      ref.read(settingsNotifierProvider.notifier).updateFirstDay(day);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
