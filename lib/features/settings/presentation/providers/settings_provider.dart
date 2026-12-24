import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../data/user_settings.dart';
import '../../domain/i_settings_repository.dart';

class SettingsNotifier extends StateNotifier<UserSettings> {
  SettingsNotifier(this._repository) : super(UserSettings.defaults()) {
    _init();
  }

  final ISettingsRepository _repository;

  Future<void> _init() async {
    final settings = await _repository.get();
    state = settings;
    // Start listening to the stream in case settings are patched from elsewhere
    _repository.watch().listen((s) {
      if (mounted) {
        state = s;
      }
    });
  }

  Future<void> updateTheme(AppThemeMode mode) async {
    final updated = await _repository.patch((s) => s.copyWith(themeMode: mode));
    state = updated;
  }

  Future<void> updateLanguage(AppLanguage lang) async {
    final updated = await _repository.patch((s) => s.copyWith(language: lang));
    state = updated;
  }

  Future<void> updateCurrency(String currency) async {
    final updated = await _repository.patch(
      (s) => s.copyWith(currency: currency),
    );
    state = updated;
  }

  Future<void> updateFirstDay(int day) async {
    final updated = await _repository.patch(
      (s) => s.copyWith(firstDayOfMonth: day),
    );
    state = updated;
  }

  Future<void> updateSyncTime(DateTime time) async {
    final updated = await _repository.patch(
      (s) => s.copyWith(lastSyncedAt: time),
    );
    state = updated;
  }
}

/// Global settings provider.
final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, UserSettings>((ref) {
      final repo = getIt<ISettingsRepository>();
      return SettingsNotifier(repo);
    });
