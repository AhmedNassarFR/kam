import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/radius.dart';
import '../theme/spacing.dart';

/// The glass surface every card in the app is made of.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.strong = false,
    this.color,
    this.borderColor,
    this.borderRadius = AppRadius.card,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// More opaque glass, for cards carrying a lot of text.
  final bool strong;
  final Color? color;
  final Color? borderColor;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final shape = RoundedRectangleBorder(
      borderRadius: borderRadius,
      side: BorderSide(color: borderColor ?? p.glassBorder),
    );
    final content = Padding(padding: padding, child: child);

    return Material(
      color: color ?? (strong ? p.glassStrong : p.glass),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
    );
  }
}
