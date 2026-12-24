import 'package:flutter/material.dart';
import '../../../../core/utils/icon_resolver.dart';
import '../../data/models/category_model.dart';

extension CategoryDisplay on CategoryModel {
  /// The name in the app's language, falling back to the other one.
  String label(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final preferred = arabic ? nameAr : name;
    if (preferred.trim().isNotEmpty) return preferred;
    return arabic ? name : nameAr;
  }
}

/// A category's icon on a soft disc of its colour.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.colorValue,
    this.size = 44,
  });

  /// Stored icon code point, as kept on categories and transactions.
  final String? icon;
  final int? colorValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue ?? 0xFF6366F1);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(
        IconResolver.fromCodePointString(icon),
        color: color,
        size: size * 0.46,
      ),
    );
  }
}
