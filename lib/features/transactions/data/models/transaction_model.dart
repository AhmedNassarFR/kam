import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/constants/app_enums.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

/// Immutable domain model for a single financial transaction.
/// Serializable to JSON for both Hive persistence and Firestore sync.
@freezed
abstract class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    /// Unique identifier (UUID v4).
    required String id,

    /// Short display title, e.g. "فاتورة كهرباء".
    required String title,

    /// Optional longer description.
    String? description,

    /// Amount in the user's chosen currency (always positive).
    required double amount,

    /// Whether this is an expense or income.
    required TransactionKind kind,

    /// ID of the associated [CategoryModel].
    required String categoryId,

    /// Cached category name (denormalized for display without extra lookup).
    String? categoryName,

    /// Cached category color value.
    int? categoryColor,

    /// Cached category icon name.
    String? categoryIcon,

    /// The date & time of the transaction (user-selected).
    required DateTime date,

    /// Remote URL of uploaded receipt (Firebase Storage).
    String? receiptUrl,

    /// Local file path of receipt (before upload / offline fallback).
    String? receiptLocalPath,

    /// Whether this transaction has been synced to Firestore.
    @Default(false) bool isSynced,

    /// Soft-delete flag (used for sync conflict resolution).
    @Default(false) bool isDeleted,

    /// Server-side timestamp for conflict resolution (last-write-wins).
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TransactionModel;

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
}
