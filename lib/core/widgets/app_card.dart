import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/radius.dart';
import '../theme/shadows.dart';
import '../theme/spacing.dart';

/// A styled card container.
/// Wraps content in a rounded surface with optional gradient border and glow.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderRadius,
    this.shadows,
    this.gradient,
    this.border,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;
  final BoxBorder? border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedColor = color ?? theme.colorScheme.surface;
    final resolvedRadius = borderRadius ?? AppRadius.card;

    Widget content = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: gradient == null ? resolvedColor : null,
        gradient: gradient,
        borderRadius: resolvedRadius,
        boxShadow: shadows ?? AppShadows.card,
        border: border,
      ),
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: resolvedRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: resolvedRadius,
          child: content,
        ),
      );
    }

    return content;
  }
}

/// A gradient card for the balance/summary widgets.
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    required this.colors,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final List<Color> colors;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      shadows: [
        BoxShadow(
          color: colors.first.withValues(alpha: 0.4),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}

/// A glass-morphism style card.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.whiteAlpha8,
      border: Border.all(color: AppColors.whiteAlpha12, width: 1),
      padding: padding,
      onTap: onTap,
      shadows: const [],
      child: child,
    );
  }
}
