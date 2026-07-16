// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    _CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      colorValue: (json['colorValue'] as num).toInt(),
      icon: json['icon'] as String,
      kind: $enumDecode(_$CategoryKindEnumMap, json['kind']),
      isDefault: json['isDefault'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool? ?? false,
      sortOrder: (json['sortOrder'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$CategoryModelToJson(_CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameAr': instance.nameAr,
      'colorValue': instance.colorValue,
      'icon': instance.icon,
      'kind': _$CategoryKindEnumMap[instance.kind]!,
      'isDefault': instance.isDefault,
      'isDeleted': instance.isDeleted,
      'sortOrder': instance.sortOrder,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$CategoryKindEnumMap = {
  CategoryKind.expense: 'expense',
  CategoryKind.income: 'income',
};
