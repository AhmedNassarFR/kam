// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserSettings {

/// ISO currency code, e.g. "EGP".
 String get currency;/// Selected theme mode.
 AppThemeMode get themeMode;/// Selected app language.
 AppLanguage get language;/// First day of the financial month (1–28).
 int get firstDayOfMonth;/// Whether this is the very first launch (used to seed categories).
 bool get isFirstLaunch;/// Firebase UID of the signed-in user (null when not signed in).
 String? get userId;/// Display name from Google account.
 String? get displayName;/// Email from Google account.
 String? get email;/// Photo URL from Google account.
 String? get photoUrl;/// Timestamp of last successful sync.
 DateTime? get lastSyncedAt;
/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserSettingsCopyWith<UserSettings> get copyWith => _$UserSettingsCopyWithImpl<UserSettings>(this as UserSettings, _$identity);

  /// Serializes this UserSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserSettings&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.language, language) || other.language == language)&&(identical(other.firstDayOfMonth, firstDayOfMonth) || other.firstDayOfMonth == firstDayOfMonth)&&(identical(other.isFirstLaunch, isFirstLaunch) || other.isFirstLaunch == isFirstLaunch)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.email, email) || other.email == email)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.lastSyncedAt, lastSyncedAt) || other.lastSyncedAt == lastSyncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currency,themeMode,language,firstDayOfMonth,isFirstLaunch,userId,displayName,email,photoUrl,lastSyncedAt);

@override
String toString() {
  return 'UserSettings(currency: $currency, themeMode: $themeMode, language: $language, firstDayOfMonth: $firstDayOfMonth, isFirstLaunch: $isFirstLaunch, userId: $userId, displayName: $displayName, email: $email, photoUrl: $photoUrl, lastSyncedAt: $lastSyncedAt)';
}


}

/// @nodoc
abstract mixin class $UserSettingsCopyWith<$Res>  {
  factory $UserSettingsCopyWith(UserSettings value, $Res Function(UserSettings) _then) = _$UserSettingsCopyWithImpl;
@useResult
$Res call({
 String currency, AppThemeMode themeMode, AppLanguage language, int firstDayOfMonth, bool isFirstLaunch, String? userId, String? displayName, String? email, String? photoUrl, DateTime? lastSyncedAt
});




}
/// @nodoc
class _$UserSettingsCopyWithImpl<$Res>
    implements $UserSettingsCopyWith<$Res> {
  _$UserSettingsCopyWithImpl(this._self, this._then);

  final UserSettings _self;
  final $Res Function(UserSettings) _then;

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? themeMode = null,Object? language = null,Object? firstDayOfMonth = null,Object? isFirstLaunch = null,Object? userId = freezed,Object? displayName = freezed,Object? email = freezed,Object? photoUrl = freezed,Object? lastSyncedAt = freezed,}) {
  return _then(_self.copyWith(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,firstDayOfMonth: null == firstDayOfMonth ? _self.firstDayOfMonth : firstDayOfMonth // ignore: cast_nullable_to_non_nullable
as int,isFirstLaunch: null == isFirstLaunch ? _self.isFirstLaunch : isFirstLaunch // ignore: cast_nullable_to_non_nullable
as bool,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,lastSyncedAt: freezed == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserSettings].
extension UserSettingsPatterns on UserSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserSettings value)  $default,){
final _that = this;
switch (_that) {
case _UserSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserSettings value)?  $default,){
final _that = this;
switch (_that) {
case _UserSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currency,  AppThemeMode themeMode,  AppLanguage language,  int firstDayOfMonth,  bool isFirstLaunch,  String? userId,  String? displayName,  String? email,  String? photoUrl,  DateTime? lastSyncedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserSettings() when $default != null:
return $default(_that.currency,_that.themeMode,_that.language,_that.firstDayOfMonth,_that.isFirstLaunch,_that.userId,_that.displayName,_that.email,_that.photoUrl,_that.lastSyncedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currency,  AppThemeMode themeMode,  AppLanguage language,  int firstDayOfMonth,  bool isFirstLaunch,  String? userId,  String? displayName,  String? email,  String? photoUrl,  DateTime? lastSyncedAt)  $default,) {final _that = this;
switch (_that) {
case _UserSettings():
return $default(_that.currency,_that.themeMode,_that.language,_that.firstDayOfMonth,_that.isFirstLaunch,_that.userId,_that.displayName,_that.email,_that.photoUrl,_that.lastSyncedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currency,  AppThemeMode themeMode,  AppLanguage language,  int firstDayOfMonth,  bool isFirstLaunch,  String? userId,  String? displayName,  String? email,  String? photoUrl,  DateTime? lastSyncedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserSettings() when $default != null:
return $default(_that.currency,_that.themeMode,_that.language,_that.firstDayOfMonth,_that.isFirstLaunch,_that.userId,_that.displayName,_that.email,_that.photoUrl,_that.lastSyncedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserSettings implements UserSettings {
  const _UserSettings({this.currency = AppConstants.defaultCurrency, this.themeMode = AppThemeMode.dark, this.language = AppLanguage.arabic, this.firstDayOfMonth = AppConstants.defaultFirstDayOfMonth, this.isFirstLaunch = true, this.userId, this.displayName, this.email, this.photoUrl, this.lastSyncedAt});
  factory _UserSettings.fromJson(Map<String, dynamic> json) => _$UserSettingsFromJson(json);

/// ISO currency code, e.g. "EGP".
@override@JsonKey() final  String currency;
/// Selected theme mode.
@override@JsonKey() final  AppThemeMode themeMode;
/// Selected app language.
@override@JsonKey() final  AppLanguage language;
/// First day of the financial month (1–28).
@override@JsonKey() final  int firstDayOfMonth;
/// Whether this is the very first launch (used to seed categories).
@override@JsonKey() final  bool isFirstLaunch;
/// Firebase UID of the signed-in user (null when not signed in).
@override final  String? userId;
/// Display name from Google account.
@override final  String? displayName;
/// Email from Google account.
@override final  String? email;
/// Photo URL from Google account.
@override final  String? photoUrl;
/// Timestamp of last successful sync.
@override final  DateTime? lastSyncedAt;

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserSettingsCopyWith<_UserSettings> get copyWith => __$UserSettingsCopyWithImpl<_UserSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserSettings&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.language, language) || other.language == language)&&(identical(other.firstDayOfMonth, firstDayOfMonth) || other.firstDayOfMonth == firstDayOfMonth)&&(identical(other.isFirstLaunch, isFirstLaunch) || other.isFirstLaunch == isFirstLaunch)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.email, email) || other.email == email)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.lastSyncedAt, lastSyncedAt) || other.lastSyncedAt == lastSyncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currency,themeMode,language,firstDayOfMonth,isFirstLaunch,userId,displayName,email,photoUrl,lastSyncedAt);

@override
String toString() {
  return 'UserSettings(currency: $currency, themeMode: $themeMode, language: $language, firstDayOfMonth: $firstDayOfMonth, isFirstLaunch: $isFirstLaunch, userId: $userId, displayName: $displayName, email: $email, photoUrl: $photoUrl, lastSyncedAt: $lastSyncedAt)';
}


}

/// @nodoc
abstract mixin class _$UserSettingsCopyWith<$Res> implements $UserSettingsCopyWith<$Res> {
  factory _$UserSettingsCopyWith(_UserSettings value, $Res Function(_UserSettings) _then) = __$UserSettingsCopyWithImpl;
@override @useResult
$Res call({
 String currency, AppThemeMode themeMode, AppLanguage language, int firstDayOfMonth, bool isFirstLaunch, String? userId, String? displayName, String? email, String? photoUrl, DateTime? lastSyncedAt
});




}
/// @nodoc
class __$UserSettingsCopyWithImpl<$Res>
    implements _$UserSettingsCopyWith<$Res> {
  __$UserSettingsCopyWithImpl(this._self, this._then);

  final _UserSettings _self;
  final $Res Function(_UserSettings) _then;

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? themeMode = null,Object? language = null,Object? firstDayOfMonth = null,Object? isFirstLaunch = null,Object? userId = freezed,Object? displayName = freezed,Object? email = freezed,Object? photoUrl = freezed,Object? lastSyncedAt = freezed,}) {
  return _then(_UserSettings(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,firstDayOfMonth: null == firstDayOfMonth ? _self.firstDayOfMonth : firstDayOfMonth // ignore: cast_nullable_to_non_nullable
as int,isFirstLaunch: null == isFirstLaunch ? _self.isFirstLaunch : isFirstLaunch // ignore: cast_nullable_to_non_nullable
as bool,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,lastSyncedAt: freezed == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
