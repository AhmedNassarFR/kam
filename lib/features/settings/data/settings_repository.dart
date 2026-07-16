import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../domain/i_settings_repository.dart';
import 'user_settings.dart';

/// [ISettingsRepository] backed by SharedPreferences.
/// Settings are stored as a single JSON blob under [AppConstants.prefCurrency] key.
class SettingsRepository implements ISettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _settingsKey = 'user_settings_v1';

  final StreamController<UserSettings> _controller =
      StreamController<UserSettings>.broadcast();

  // ── ISettingsRepository ───────────────────────────────────────────────────

  @override
  Future<UserSettings> get() async {
    final json = _prefs.getString(_settingsKey);
    if (json == null) return UserSettings.defaults();
    try {
      return UserSettings.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return UserSettings.defaults();
    }
  }

  @override
  Stream<UserSettings> watch() => _controller.stream;

  @override
  Future<void> save(UserSettings settings) async {
    await _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    _controller.add(settings);
  }

  @override
  Future<UserSettings> patch(UserSettings Function(UserSettings) updater) async {
    final current = await get();
    final updated = updater(current);
    await save(updated);
    return updated;
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(_settingsKey);
    _controller.add(UserSettings.defaults());
  }

  /// Call this in [dispose] when the app shuts down.
  void close() => _controller.close();
}
