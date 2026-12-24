import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';

/// Round glass button; a circle stays concentric inside any rounded parent.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.size = 42,
    this.color,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  /// Solid, in the text colour: the one confirming action on a screen.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final foreground = color ?? (filled ? p.bg : p.textPrimary);

    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onPressed == null ? 0.35 : 1,
        child: Material(
          color: filled ? p.textPrimary : p.glass,
          shape: CircleBorder(
            side: BorderSide(
              color: filled ? Colors.transparent : p.glassBorder,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, size: size * 0.48, color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top bar of a pushed screen: back or close on the leading side, the title,
/// and actions on the trailing side. The confirming action of a form goes in
/// [actions] as a filled [AppIconButton].
class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.closes = false,
    this.onBack,
    this.bottom,
  });

  final String title;
  final List<Widget> actions;

  /// Shows a close cross instead of a back arrow, for forms.
  final bool closes;
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;

  static const double _barHeight = 64;

  @override
  Size get preferredSize =>
      Size.fromHeight(_barHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final canPop = Navigator.of(context).canPop();
    final localizations = MaterialLocalizations.of(context);

    return SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Row(
                children: [
                  if (canPop || onBack != null) ...[
                    AppIconButton(
                      icon: closes
                          ? Icons.close_rounded
                          : Icons.arrow_back_rounded,
                      tooltip: closes
                          ? localizations.closeButtonTooltip
                          : localizations.backButtonTooltip,
                      onPressed:
                          onBack ?? () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  for (final action in actions) ...[
                    const SizedBox(width: AppSpacing.sm),
                    action,
                  ],
                ],
              ),
            ),
          ),
          if (bottom != null) bottom!,
        ],
      ),
    );
  }
}

/// Small label above a group of cards.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xs,
        top: AppSpacing.xl,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.titleSmall.copyWith(
                color: context.kam.textSecondary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Two- or three-way switch in a glass pill.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.selectedColor,
  });

  final Map<T, String> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: p.glass,
        shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
      ),
      child: Row(
        children: [
          for (final entry in segments.entries)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: entry.key == selected
                        ? (selectedColor ?? p.textPrimary)
                        : Colors.transparent,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: entry.key == selected
                          ? (selectedColor == null ? p.bg : Colors.white)
                          : p.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
