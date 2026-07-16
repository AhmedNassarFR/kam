import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/constants/app_enums.dart';

part 'category_model.freezed.dart';
part 'category_model.g.dart';

/// Immutable domain model for a transaction category.
@freezed
abstract class CategoryModel with _$CategoryModel {
  const factory CategoryModel({
    /// Unique identifier (UUID v4).
    required String id,

    /// English name, e.g. "Groceries".
    required String name,

    /// Arabic name, e.g. "البقالة".
    required String nameAr,

    /// Color stored as ARGB int (e.g. `Colors.green.value`).
    required int colorValue,

    /// Icon identifier (Material icon name string, e.g. "shopping_cart").
    required String icon,

    /// Whether this is an expense or income category.
    required CategoryKind kind,

    /// True for built-in seeded categories (cannot be deleted).
    @Default(false) bool isDefault,

    /// Soft-delete flag.
    @Default(false) bool isDeleted,

    /// Display sort order (drag-to-reorder).
    required int sortOrder,

    /// For sync conflict resolution.
    required DateTime updatedAt,
  }) = _CategoryModel;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);
}
