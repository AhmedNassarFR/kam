import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/constants/app_constants.dart';

part 'user_settings.freezed.dart';
part 'user_settings.g.dart';

/// Persisted user preferences (SharedPreferences, JSON-encoded).
@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({
    /// ISO currency code, e.g. "EGP".
    @Default(AppConstants.defaultCurrency) String currency,

    /// Selected theme mode.
    @Default(AppThemeMode.dark) AppThemeMode themeMode,

    /// Selected app language.
    @Default(AppLanguage.arabic) AppLanguage language,

    /// First day of the financial month (1–28).
    @Default(AppConstants.defaultFirstDayOfMonth) int firstDayOfMonth,

    /// Whether this is the very first launch (used to seed categories).
    @Default(true) bool isFirstLaunch,

    /// Firebase UID of the signed-in user (null when not signed in).
    String? userId,

    /// Display name from Google account.
    String? displayName,

    /// Email from Google account.
    String? email,

    /// Photo URL from Google account.
    String? photoUrl,

    /// Timestamp of last successful sync.
    DateTime? lastSyncedAt,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  /// Default settings for a first-time user.
  factory UserSettings.defaults() => const UserSettings();
}
