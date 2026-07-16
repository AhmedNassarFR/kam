// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransactionModel _$TransactionModelFromJson(Map<String, dynamic> json) =>
    _TransactionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      amount: (json['amount'] as num).toDouble(),
      kind: $enumDecode(_$TransactionKindEnumMap, json['kind']),
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String?,
      categoryColor: (json['categoryColor'] as num?)?.toInt(),
      categoryIcon: json['categoryIcon'] as String?,
      date: DateTime.parse(json['date'] as String),
      receiptUrl: json['receiptUrl'] as String?,
      receiptLocalPath: json['receiptLocalPath'] as String?,
      isSynced: json['isSynced'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$TransactionModelToJson(_TransactionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'amount': instance.amount,
      'kind': _$TransactionKindEnumMap[instance.kind]!,
      'categoryId': instance.categoryId,
      'categoryName': instance.categoryName,
      'categoryColor': instance.categoryColor,
      'categoryIcon': instance.categoryIcon,
      'date': instance.date.toIso8601String(),
      'receiptUrl': instance.receiptUrl,
      'receiptLocalPath': instance.receiptLocalPath,
      'isSynced': instance.isSynced,
      'isDeleted': instance.isDeleted,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$TransactionKindEnumMap = {
  TransactionKind.expense: 'expense',
  TransactionKind.income: 'income',
};
