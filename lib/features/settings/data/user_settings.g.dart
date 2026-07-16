// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) =>
    _UserSettings(
      currency: json['currency'] as String? ?? AppConstants.defaultCurrency,
      themeMode:
          $enumDecodeNullable(_$AppThemeModeEnumMap, json['themeMode']) ??
          AppThemeMode.dark,
      language:
          $enumDecodeNullable(_$AppLanguageEnumMap, json['language']) ??
          AppLanguage.arabic,
      firstDayOfMonth:
          (json['firstDayOfMonth'] as num?)?.toInt() ??
          AppConstants.defaultFirstDayOfMonth,
      isFirstLaunch: json['isFirstLaunch'] as bool? ?? true,
      userId: json['userId'] as String?,
      displayName: json['displayName'] as String?,
      email: json['email'] as String?,
      photoUrl: json['photoUrl'] as String?,
      lastSyncedAt: json['lastSyncedAt'] == null
          ? null
          : DateTime.parse(json['lastSyncedAt'] as String),
    );

Map<String, dynamic> _$UserSettingsToJson(_UserSettings instance) =>
    <String, dynamic>{
      'currency': instance.currency,
      'themeMode': _$AppThemeModeEnumMap[instance.themeMode]!,
      'language': _$AppLanguageEnumMap[instance.language]!,
      'firstDayOfMonth': instance.firstDayOfMonth,
      'isFirstLaunch': instance.isFirstLaunch,
      'userId': instance.userId,
      'displayName': instance.displayName,
      'email': instance.email,
      'photoUrl': instance.photoUrl,
      'lastSyncedAt': instance.lastSyncedAt?.toIso8601String(),
    };

const _$AppThemeModeEnumMap = {
  AppThemeMode.dark: 'dark',
  AppThemeMode.light: 'light',
  AppThemeMode.system: 'system',
};

const _$AppLanguageEnumMap = {
  AppLanguage.arabic: 'arabic',
  AppLanguage.english: 'english',
};
