import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/sync/sync_queue_entry.dart';

/// Manual Hive [TypeAdapter] for [SyncQueueEntry].
///
/// Index map:
///  0 id           String
///  1 operation    int (0=create, 1=update, 2=delete)
///  2 collection   String
///  3 documentId   String
///  4 payload      String (JSON)
///  5 retries      int
///  6 createdAtMs  int
class SyncQueueEntryAdapter extends TypeAdapter<SyncQueueEntry> {
  @override
  final int typeId = AppConstants.syncQueueTypeId; // 2

  @override
  SyncQueueEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncQueueEntry(
      id: fields[0] as String,
      operation: SyncOperation.values[fields[1] as int],
      collection: fields[2] as String,
      documentId: fields[3] as String,
      payload: fields[4] as String,
      retries: fields[5] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[6] as int),
    );
  }

  @override
  void write(BinaryWriter writer, SyncQueueEntry obj) {
    writer.writeByte(7);
    writer
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.operation.index)
      ..writeByte(2)
      ..write(obj.collection)
      ..writeByte(3)
      ..write(obj.documentId)
      ..writeByte(4)
      ..write(obj.payload)
      ..writeByte(5)
      ..write(obj.retries)
      ..writeByte(6)
      ..write(obj.createdAt.millisecondsSinceEpoch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncQueueEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
