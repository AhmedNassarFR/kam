import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/appearance.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/settings_provider.dart';
import 'settings_pickers.dart';

/// Mode, accent colour, glass strength and background glow. Every change
/// shows at once.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final appearance = ref.watch(appearanceProvider);
    final mode = ref.watch(settingsNotifierProvider).themeMode;
    final notifier = ref.read(appearanceProvider.notifier);
    final isDark = p.isDark;

    final modeLabel = switch (mode) {
      AppThemeMode.system => l10n.system,
      AppThemeMode.light => l10n.light,
      AppThemeMode.dark => appearance.amoled ? l10n.amoled : l10n.dark,
    };
    final accentNames = {
      AppAccent.none: l10n.accentNone,
      AppAccent.indigo: l10n.accentIndigo,
      AppAccent.blue: l10n.accentBlue,
      AppAccent.teal: l10n.accentTeal,
      AppAccent.rose: l10n.accentRose,
      AppAccent.amber: l10n.accentAmber,
      AppAccent.custom: l10n.accentCustom,
    };

    Future<void> pickCustom() async {
      final color = await showAppSheet<Color>(
        context,
        builder: (_) => _ColorSheet(initial: appearance.customColor),
      );
      if (color == null) return;
      notifier.update(
        (a) => a.copyWith(accent: AppAccent.custom, customColor: color),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => showAppSheet<void>(
              context,
              builder: (_) => const AppearanceModeSheet(),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.appearanceMode,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: p.textPrimary,
                    ),
                  ),
                ),
                Text(
                  modeLabel,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.unfold_more_rounded, size: 18, color: p.textMuted),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.accentColor,
            style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final accent in AppAccent.values)
                _AccentDot(
                  label: accentNames[accent]!,
                  color: accent == AppAccent.custom
                      ? appearance.customColor
                      : (isDark ? accent.dark : accent.light),
                  isCustom: accent == AppAccent.custom,
                  selected: appearance.accent == accent,
                  onTap: accent == AppAccent.custom
                      ? pickCustom
                      : () =>
                            notifier.update((a) => a.copyWith(accent: accent)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.glassStrength,
            style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSegmented<GlassStrength>(
            segments: {
              GlassStrength.subtle: l10n.glassSubtle,
              GlassStrength.normal: l10n.glassNormal,
              GlassStrength.strong: l10n.glassStrong,
            },
            selected: appearance.glass,
            onChanged: (glass) =>
                notifier.update((a) => a.copyWith(glass: glass)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cornerGlow,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.cornerGlowDesc,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: appearance.glow,
                onChanged: (glow) =>
                    notifier.update((a) => a.copyWith(glow: glow)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.isCustom = false,
  });

  final String label;
  final Color color;
  final bool selected;
  final bool isCustom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final onColor = color.computeLuminance() > 0.4
        ? Colors.black
        : Colors.white;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? p.textPrimary : Colors.transparent,
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: isCustom
                  ? Icon(Icons.colorize_rounded, size: 15, color: onColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Any colour: a hue slider and a row of shades of that hue. Pops with the
/// colour on confirm.
class _ColorSheet extends StatefulWidget {
  const _ColorSheet({required this.initial});

  final Color initial;

  @override
  State<_ColorSheet> createState() => _ColorSheetState();
}

class _ColorSheetState extends State<_ColorSheet> {
  static const _lightnesses = [0.35, 0.45, 0.55, 0.65, 0.75];

  late final HSLColor _start = HSLColor.fromColor(widget.initial);
  late double _hue = _start.hue;
  late double _lightness = _lightnesses.reduce(
    (a, b) =>
        (a - _start.lightness).abs() <= (b - _start.lightness).abs() ? a : b,
  );

  Color _shade(double lightness) =>
      HSLColor.fromAHSL(1, _hue, 0.72, lightness).toColor();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final color = _shade(_lightness);
    void confirm() => Navigator.pop(context, color);

    return AppSheet(
      title: l10n.accentCustom,
      hasConfirm: true,
      onConfirm: confirm,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 56,
              decoration: ShapeDecoration(
                color: color,
                shape: const StadiumBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Container(
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                gradient: LinearGradient(
                  colors: [
                    for (var hue = 0.0; hue <= 360; hue += 60)
                      HSLColor.fromAHSL(1, hue % 360, 0.72, 0.55).toColor(),
                  ],
                ),
              ),
            ),
            Directionality(
              // The rainbow above runs left to right in both languages.
              textDirection: TextDirection.ltr,
              child: Slider(
                value: _hue,
                max: 359,
                activeColor: p.textPrimary,
                inactiveColor: p.border,
                onChanged: (hue) => setState(() => _hue = hue),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final lightness in _lightnesses)
                  GestureDetector(
                    onTap: () => setState(() => _lightness = lightness),
                    child: Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: lightness == _lightness
                              ? p.textPrimary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _shade(lightness),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: l10n.save, onPressed: confirm),
          ],
        ),
      ),
    );
  }
}
