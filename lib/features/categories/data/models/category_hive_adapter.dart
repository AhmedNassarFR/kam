import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import 'category_model.dart';

/// Manual Hive [TypeAdapter] for [CategoryModel].
///
/// Index map:
///  0 id           String
///  1 name         String
///  2 nameAr       String
///  3 colorValue   int
///  4 icon         String
///  5 kind         int (0=expense, 1=income)
///  6 isDefault    bool
///  7 isDeleted    bool
///  8 sortOrder    int
///  9 updatedAtMs  int
class CategoryModelAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = AppConstants.categoryTypeId; // 1

  @override
  CategoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CategoryModel(
      id: fields[0] as String,
      name: fields[1] as String,
      nameAr: fields[2] as String,
      colorValue: fields[3] as int,
      icon: fields[4] as String,
      kind: CategoryKind.values[fields[5] as int],
      isDefault: fields[6] as bool? ?? false,
      isDeleted: fields[7] as bool? ?? false,
      sortOrder: fields[8] as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[9] as int),
    );
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    writer.writeByte(10);
    writer
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.nameAr)
      ..writeByte(3)
      ..write(obj.colorValue)
      ..writeByte(4)
      ..write(obj.icon)
      ..writeByte(5)
      ..write(obj.kind.index)
      ..writeByte(6)
      ..write(obj.isDefault)
      ..writeByte(7)
      ..write(obj.isDeleted)
      ..writeByte(8)
      ..write(obj.sortOrder)
      ..writeByte(9)
      ..write(obj.updatedAt.millisecondsSinceEpoch);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
