import '../../../../core/constants/app_enums.dart';

/// An entry in the local sync queue.
/// Stored in Hive and consumed by [SyncQueueProcessor].
class SyncQueueEntry {
  SyncQueueEntry({
    required this.id,
    required this.operation,
    required this.collection,
    required this.documentId,
    required this.payload,
    this.retries = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Unique queue entry ID.
  final String id;

  /// The Firestore operation to perform.
  final SyncOperation operation;

  /// Firestore collection name (e.g. "transactions").
  final String collection;

  /// Firestore document ID.
  final String documentId;

  /// JSON-encoded document payload (empty string for delete).
  final String payload;

  /// Number of failed upload attempts.
  final int retries;

  /// When this entry was queued.
  final DateTime createdAt;

  SyncQueueEntry copyWith({
    String? id,
    SyncOperation? operation,
    String? collection,
    String? documentId,
    String? payload,
    int? retries,
    DateTime? createdAt,
  }) {
    return SyncQueueEntry(
      id: id ?? this.id,
      operation: operation ?? this.operation,
      collection: collection ?? this.collection,
      documentId: documentId ?? this.documentId,
      payload: payload ?? this.payload,
      retries: retries ?? this.retries,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
