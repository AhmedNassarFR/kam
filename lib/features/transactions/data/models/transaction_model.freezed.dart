// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransactionModel {

/// Unique identifier (UUID v4).
 String get id;/// Short display title, e.g. "فاتورة كهرباء".
 String get title;/// Optional longer description.
 String? get description;/// Amount in the user's chosen currency (always positive).
 double get amount;/// Whether this is an expense or income.
 TransactionKind get kind;/// ID of the associated [CategoryModel].
 String get categoryId;/// Cached category name (denormalized for display without extra lookup).
 String? get categoryName;/// Cached category color value.
 int? get categoryColor;/// Cached category icon name.
 String? get categoryIcon;/// The date & time of the transaction (user-selected).
 DateTime get date;/// Remote URL of uploaded receipt (Firebase Storage).
 String? get receiptUrl;/// Local file path of receipt (before upload / offline fallback).
 String? get receiptLocalPath;/// Whether this transaction has been synced to Firestore.
 bool get isSynced;/// Soft-delete flag (used for sync conflict resolution).
 bool get isDeleted;/// Server-side timestamp for conflict resolution (last-write-wins).
 DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of TransactionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionModelCopyWith<TransactionModel> get copyWith => _$TransactionModelCopyWithImpl<TransactionModel>(this as TransactionModel, _$identity);

  /// Serializes this TransactionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryColor, categoryColor) || other.categoryColor == categoryColor)&&(identical(other.categoryIcon, categoryIcon) || other.categoryIcon == categoryIcon)&&(identical(other.date, date) || other.date == date)&&(identical(other.receiptUrl, receiptUrl) || other.receiptUrl == receiptUrl)&&(identical(other.receiptLocalPath, receiptLocalPath) || other.receiptLocalPath == receiptLocalPath)&&(identical(other.isSynced, isSynced) || other.isSynced == isSynced)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,amount,kind,categoryId,categoryName,categoryColor,categoryIcon,date,receiptUrl,receiptLocalPath,isSynced,isDeleted,createdAt,updatedAt);

@override
String toString() {
  return 'TransactionModel(id: $id, title: $title, description: $description, amount: $amount, kind: $kind, categoryId: $categoryId, categoryName: $categoryName, categoryColor: $categoryColor, categoryIcon: $categoryIcon, date: $date, receiptUrl: $receiptUrl, receiptLocalPath: $receiptLocalPath, isSynced: $isSynced, isDeleted: $isDeleted, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $TransactionModelCopyWith<$Res>  {
  factory $TransactionModelCopyWith(TransactionModel value, $Res Function(TransactionModel) _then) = _$TransactionModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? description, double amount, TransactionKind kind, String categoryId, String? categoryName, int? categoryColor, String? categoryIcon, DateTime date, String? receiptUrl, String? receiptLocalPath, bool isSynced, bool isDeleted, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$TransactionModelCopyWithImpl<$Res>
    implements $TransactionModelCopyWith<$Res> {
  _$TransactionModelCopyWithImpl(this._self, this._then);

  final TransactionModel _self;
  final $Res Function(TransactionModel) _then;

/// Create a copy of TransactionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? amount = null,Object? kind = null,Object? categoryId = null,Object? categoryName = freezed,Object? categoryColor = freezed,Object? categoryIcon = freezed,Object? date = null,Object? receiptUrl = freezed,Object? receiptLocalPath = freezed,Object? isSynced = null,Object? isDeleted = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryColor: freezed == categoryColor ? _self.categoryColor : categoryColor // ignore: cast_nullable_to_non_nullable
as int?,categoryIcon: freezed == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,receiptUrl: freezed == receiptUrl ? _self.receiptUrl : receiptUrl // ignore: cast_nullable_to_non_nullable
as String?,receiptLocalPath: freezed == receiptLocalPath ? _self.receiptLocalPath : receiptLocalPath // ignore: cast_nullable_to_non_nullable
as String?,isSynced: null == isSynced ? _self.isSynced : isSynced // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionModel].
extension TransactionModelPatterns on TransactionModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionModel value)  $default,){
final _that = this;
switch (_that) {
case _TransactionModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionModel value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  double amount,  TransactionKind kind,  String categoryId,  String? categoryName,  int? categoryColor,  String? categoryIcon,  DateTime date,  String? receiptUrl,  String? receiptLocalPath,  bool isSynced,  bool isDeleted,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.amount,_that.kind,_that.categoryId,_that.categoryName,_that.categoryColor,_that.categoryIcon,_that.date,_that.receiptUrl,_that.receiptLocalPath,_that.isSynced,_that.isDeleted,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  double amount,  TransactionKind kind,  String categoryId,  String? categoryName,  int? categoryColor,  String? categoryIcon,  DateTime date,  String? receiptUrl,  String? receiptLocalPath,  bool isSynced,  bool isDeleted,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TransactionModel():
return $default(_that.id,_that.title,_that.description,_that.amount,_that.kind,_that.categoryId,_that.categoryName,_that.categoryColor,_that.categoryIcon,_that.date,_that.receiptUrl,_that.receiptLocalPath,_that.isSynced,_that.isDeleted,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? description,  double amount,  TransactionKind kind,  String categoryId,  String? categoryName,  int? categoryColor,  String? categoryIcon,  DateTime date,  String? receiptUrl,  String? receiptLocalPath,  bool isSynced,  bool isDeleted,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TransactionModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.amount,_that.kind,_that.categoryId,_that.categoryName,_that.categoryColor,_that.categoryIcon,_that.date,_that.receiptUrl,_that.receiptLocalPath,_that.isSynced,_that.isDeleted,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionModel implements TransactionModel {
  const _TransactionModel({required this.id, required this.title, this.description, required this.amount, required this.kind, required this.categoryId, this.categoryName, this.categoryColor, this.categoryIcon, required this.date, this.receiptUrl, this.receiptLocalPath, this.isSynced = false, this.isDeleted = false, required this.createdAt, required this.updatedAt});
  factory _TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);

/// Unique identifier (UUID v4).
@override final  String id;
/// Short display title, e.g. "فاتورة كهرباء".
@override final  String title;
/// Optional longer description.
@override final  String? description;
/// Amount in the user's chosen currency (always positive).
@override final  double amount;
/// Whether this is an expense or income.
@override final  TransactionKind kind;
/// ID of the associated [CategoryModel].
@override final  String categoryId;
/// Cached category name (denormalized for display without extra lookup).
@override final  String? categoryName;
/// Cached category color value.
@override final  int? categoryColor;
/// Cached category icon name.
@override final  String? categoryIcon;
/// The date & time of the transaction (user-selected).
@override final  DateTime date;
/// Remote URL of uploaded receipt (Firebase Storage).
@override final  String? receiptUrl;
/// Local file path of receipt (before upload / offline fallback).
@override final  String? receiptLocalPath;
/// Whether this transaction has been synced to Firestore.
@override@JsonKey() final  bool isSynced;
/// Soft-delete flag (used for sync conflict resolution).
@override@JsonKey() final  bool isDeleted;
/// Server-side timestamp for conflict resolution (last-write-wins).
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of TransactionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionModelCopyWith<_TransactionModel> get copyWith => __$TransactionModelCopyWithImpl<_TransactionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryColor, categoryColor) || other.categoryColor == categoryColor)&&(identical(other.categoryIcon, categoryIcon) || other.categoryIcon == categoryIcon)&&(identical(other.date, date) || other.date == date)&&(identical(other.receiptUrl, receiptUrl) || other.receiptUrl == receiptUrl)&&(identical(other.receiptLocalPath, receiptLocalPath) || other.receiptLocalPath == receiptLocalPath)&&(identical(other.isSynced, isSynced) || other.isSynced == isSynced)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,amount,kind,categoryId,categoryName,categoryColor,categoryIcon,date,receiptUrl,receiptLocalPath,isSynced,isDeleted,createdAt,updatedAt);

@override
String toString() {
  return 'TransactionModel(id: $id, title: $title, description: $description, amount: $amount, kind: $kind, categoryId: $categoryId, categoryName: $categoryName, categoryColor: $categoryColor, categoryIcon: $categoryIcon, date: $date, receiptUrl: $receiptUrl, receiptLocalPath: $receiptLocalPath, isSynced: $isSynced, isDeleted: $isDeleted, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TransactionModelCopyWith<$Res> implements $TransactionModelCopyWith<$Res> {
  factory _$TransactionModelCopyWith(_TransactionModel value, $Res Function(_TransactionModel) _then) = __$TransactionModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? description, double amount, TransactionKind kind, String categoryId, String? categoryName, int? categoryColor, String? categoryIcon, DateTime date, String? receiptUrl, String? receiptLocalPath, bool isSynced, bool isDeleted, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$TransactionModelCopyWithImpl<$Res>
    implements _$TransactionModelCopyWith<$Res> {
  __$TransactionModelCopyWithImpl(this._self, this._then);

  final _TransactionModel _self;
  final $Res Function(_TransactionModel) _then;

/// Create a copy of TransactionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? amount = null,Object? kind = null,Object? categoryId = null,Object? categoryName = freezed,Object? categoryColor = freezed,Object? categoryIcon = freezed,Object? date = null,Object? receiptUrl = freezed,Object? receiptLocalPath = freezed,Object? isSynced = null,Object? isDeleted = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_TransactionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryColor: freezed == categoryColor ? _self.categoryColor : categoryColor // ignore: cast_nullable_to_non_nullable
as int?,categoryIcon: freezed == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,receiptUrl: freezed == receiptUrl ? _self.receiptUrl : receiptUrl // ignore: cast_nullable_to_non_nullable
as String?,receiptLocalPath: freezed == receiptLocalPath ? _self.receiptLocalPath : receiptLocalPath // ignore: cast_nullable_to_non_nullable
as String?,isSynced: null == isSynced ? _self.isSynced : isSynced // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
