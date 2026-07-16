import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import 'sync_queue_entry.dart';

/// Helper class to queue operations to the local Hive sync queue box.
abstract final class SyncQueueHelper {
  static final _box = Hive.box<SyncQueueEntry>(AppConstants.syncQueueBox);
  static const _uuid = Uuid();

  /// Queue a create, update, or delete operation for Firestore sync.
  static Future<void> queue({
    required SyncOperation operation,
    required String collection,
    required String documentId,
    required Map<String, dynamic> payload,
  }) async {
    final entryId = _uuid.v4();
    final entry = SyncQueueEntry(
      id: entryId,
      operation: operation,
      collection: collection,
      documentId: documentId,
      payload: jsonEncode(payload),
    );
    await _box.put(entryId, entry);
  }

  /// Queue a delete operation (payload is empty).
  static Future<void> queueDelete({
    required String collection,
    required String documentId,
  }) async {
    final entryId = _uuid.v4();
    final entry = SyncQueueEntry(
      id: entryId,
      operation: SyncOperation.delete,
      collection: collection,
      documentId: documentId,
      payload: '',
    );
    await _box.put(entryId, entry);
  }
}
