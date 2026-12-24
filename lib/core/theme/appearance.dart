import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../di/injection.dart';
import 'app_colors.dart';
import 'app_theme.dart';

/// Accent colours offered in Settings, each with a light- and a dark-mode
/// shade. [none] keeps the app black and white; [custom] is any colour.
enum AppAccent {
  none(Color(0xFF12151C), Color(0xFFF2F2F4)),
  indigo(Color(0xFF4F46E5), Color(0xFF8B8DF8)),
  blue(Color(0xFF2563EB), Color(0xFF60A5FA)),
  teal(Color(0xFF0F766E), Color(0xFF2DD4BF)),
  rose(Color(0xFFE11D48), Color(0xFFFB7185)),
  amber(Color(0xFFB45309), Color(0xFFFBBF24)),
  custom(Color(0xFF4F46E5), Color(0xFF4F46E5));

  const AppAccent(this.light, this.dark);

  final Color light;
  final Color dark;
}

/// How solid the glass cards are.
enum GlassStrength {
  subtle(0.55),
  normal(1),
  strong(1.7);

  const GlassStrength(this.factor);

  final double factor;
}

@immutable
class Appearance {
  const Appearance({
    this.amoled = true,
    this.accent = AppAccent.indigo,
    this.customColor = const Color(0xFF4F46E5),
    this.glass = GlassStrength.normal,
    this.glow = true,
  });

  /// Dark mode on true black instead of charcoal.
  final bool amoled;
  final AppAccent accent;
  final Color customColor;
  final GlassStrength glass;

  /// The accent glowing from the bottom corner of the background.
  final bool glow;

  static const _amoledKey = 'pref_appearance_amoled';
  static const _accentKey = 'pref_appearance_accent';
  static const _customKey = 'pref_appearance_custom_color';
  static const _glassKey = 'pref_appearance_glass';
  static const _glowKey = 'pref_appearance_glow';

  factory Appearance.load(SharedPreferences prefs) {
    T byName<T extends Enum>(List<T> values, String key, T fallback) {
      final name = prefs.getString(key);
      return values.where((v) => v.name == name).firstOrNull ?? fallback;
    }

    const defaults = Appearance();
    return Appearance(
      amoled: prefs.getBool(_amoledKey) ?? defaults.amoled,
      accent: byName(AppAccent.values, _accentKey, defaults.accent),
      customColor: Color(
        prefs.getInt(_customKey) ?? defaults.customColor.toARGB32(),
      ),
      glass: byName(GlassStrength.values, _glassKey, defaults.glass),
      glow: prefs.getBool(_glowKey) ?? defaults.glow,
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setBool(_amoledKey, amoled);
    await prefs.setString(_accentKey, accent.name);
    await prefs.setInt(_customKey, customColor.toARGB32());
    await prefs.setString(_glassKey, glass.name);
    await prefs.setBool(_glowKey, glow);
  }

  Appearance copyWith({
    bool? amoled,
    AppAccent? accent,
    Color? customColor,
    GlassStrength? glass,
    bool? glow,
  }) {
    return Appearance(
      amoled: amoled ?? this.amoled,
      accent: accent ?? this.accent,
      customColor: customColor ?? this.customColor,
      glass: glass ?? this.glass,
      glow: glow ?? this.glow,
    );
  }

  KamPalette palette(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = !isDark
        ? KamPalette.light
        : (amoled ? KamPalette.amoled : KamPalette.dark);
    final color = switch (accent) {
      AppAccent.none => null,
      AppAccent.custom => customColor,
      _ => isDark ? accent.dark : accent.light,
    };
    // Text on the accent: black on light colours, white on dark ones.
    final onAccent = accent == AppAccent.custom
        ? (customColor.computeLuminance() > 0.4 ? Colors.black : Colors.white)
        : (isDark ? Colors.black : Colors.white);

    return base.styled(
      accent: color,
      onAccent: onAccent,
      glassStrength: glass.factor,
      glow: glow,
    );
  }
}

class AppearanceNotifier extends StateNotifier<Appearance> {
  AppearanceNotifier(this._prefs) : super(Appearance.load(_prefs));

  final SharedPreferences _prefs;

  void update(Appearance Function(Appearance) change) {
    state = change(state);
    state.save(_prefs);
  }
}

final appearanceProvider =
    StateNotifierProvider<AppearanceNotifier, Appearance>(
      (ref) => AppearanceNotifier(getIt<SharedPreferences>()),
    );

final lightThemeProvider = Provider<ThemeData>(
  (ref) =>
      AppTheme.build(ref.watch(appearanceProvider).palette(Brightness.light)),
);

final darkThemeProvider = Provider<ThemeData>(
  (ref) =>
      AppTheme.build(ref.watch(appearanceProvider).palette(Brightness.dark)),
);
