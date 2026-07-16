import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import 'transaction_model.dart';

/// Manual Hive [TypeAdapter] for [TransactionModel].
/// Field indices must never change once data is written to disk.
///
/// Index map:
///  0 id            String
///  1 title         String
///  2 description   String?
///  3 amount        double
///  4 kind          int (0=expense, 1=income)
///  5 categoryId    String
///  6 categoryName  String?
///  7 categoryColor int?
///  8 categoryIcon  String?
///  9 dateMs        int
/// 10 receiptUrl    String?
/// 11 receiptLocal  String?
/// 12 isSynced      bool
/// 13 isDeleted     bool
/// 14 createdAtMs   int
/// 15 updatedAtMs   int
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = AppConstants.transactionTypeId; // 0

  @override
  TransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      amount: fields[3] as double,
      kind: TransactionKind.values[fields[4] as int],
      categoryId: fields[5] as String,
      categoryName: fields[6] as String?,
      categoryColor: fields[7] as int?,
      categoryIcon: fields[8] as String?,
      date: DateTime.fromMillisecondsSinceEpoch(fields[9] as int),
      receiptUrl: fields[10] as String?,
      receiptLocalPath: fields[11] as String?,
      isSynced: fields[12] as bool? ?? false,
      isDeleted: fields[13] as bool? ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[14] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[15] as int),
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeByte(16);
    writer
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.kind.index)
      ..writeByte(5)
      ..write(obj.categoryId)
      ..writeByte(6)
      ..write(obj.categoryName)
      ..writeByte(7)
      ..write(obj.categoryColor)
      ..writeByte(8)
      ..write(obj.categoryIcon)
      ..writeByte(9)
      ..write(obj.date.millisecondsSinceEpoch)
      ..writeByte(10)
      ..write(obj.receiptUrl)
      ..writeByte(11)
      ..write(obj.receiptLocalPath)
      ..writeByte(12)
      ..write(obj.isSynced)
      ..writeByte(13)
      ..write(obj.isDeleted)
      ..writeByte(14)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(15)
      ..write(obj.updatedAt.millisecondsSinceEpoch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
