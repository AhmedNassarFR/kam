import '../data/user_settings.dart';

/// Abstract contract for settings persistence (SharedPreferences).
abstract class ISettingsRepository {
  /// Returns the current settings. Falls back to [UserSettings.defaults()].
  Future<UserSettings> get();

  /// Stream that emits whenever settings change.
  Stream<UserSettings> watch();

  /// Persists the full settings object.
  Future<void> save(UserSettings settings);

  /// Updates only the provided fields (patch update).
  Future<UserSettings> patch(UserSettings Function(UserSettings) updater);

  /// Clears all stored settings (sign-out / reset).
  Future<void> clear();
}
