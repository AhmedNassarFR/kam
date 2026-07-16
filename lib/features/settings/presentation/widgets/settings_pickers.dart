import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../providers/settings_provider.dart';

/// Bottom sheet to select currency.
class CurrencyPickerSheet extends ConsumerWidget {
  const CurrencyPickerSheet({super.key});

  static const _currencies = [
    ('EGP', 'جنيه مصري (EGP)'),
    ('USD', 'دولار أمريكي (USD)'),
    ('EUR', 'يورو (EUR)'),
    ('SAR', 'ريال سعودي (SAR)'),
    ('AED', 'درهم إماراتي (AED)'),
    ('KWD', 'دينار كويتي (KWD)'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCurrency = ref.watch(settingsNotifierProvider).currency;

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
                  'اختر العملة الافتراضية',
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ..._currencies.map((currency) {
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
                  'اختر مظهر التطبيق',
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              trailing: currentTheme == AppThemeMode.light
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: const Text('المظهر الفاتح', textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateTheme(AppThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              trailing: currentTheme == AppThemeMode.dark
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: const Text('المظهر الداكن (الافتراضي)', textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateTheme(AppThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              trailing: currentTheme == AppThemeMode.system
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: const Text('حسب إعدادات النظام', textAlign: TextAlign.right),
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
                  'اختر لغة التطبيق',
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              trailing: currentLang == AppLanguage.arabic
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: const Text('العربية', textAlign: TextAlign.right),
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).updateLanguage(AppLanguage.arabic);
                Navigator.pop(context);
              },
            ),
            ListTile(
              trailing: currentLang == AppLanguage.english
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              title: const Text('English', textAlign: TextAlign.right),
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
                  'بداية الدورة المالية',
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'حدد اليوم الأول لبداية احتساب ميزانيتك الشهرية وتلقي الرواتب.',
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
                    title: Text('يوم $day من الشهر', textAlign: TextAlign.right),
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
