import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/generated/app_localizations.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/appearance.dart';
import 'core/constants/app_enums.dart';
import 'core/widgets/animated_splash.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const KamRoot());
}

/// Shows the splash from the first frame and starts the app underneath it as
/// soon as storage and Firebase are up, so startup work costs no blank time.
class KamRoot extends StatefulWidget {
  const KamRoot({super.key});

  @override
  State<KamRoot> createState() => _KamRootState();
}

class _KamRootState extends State<KamRoot> {
  bool _ready = false;
  bool _splashDone = false;
  KamPalette? _splashPalette;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final palette = _savedPalette(await SharedPreferences.getInstance());
    if (palette != null && mounted) setState(() => _splashPalette = palette);

    await initApp();

    if (Firebase.apps.isNotEmpty) {
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }

    if (mounted) setState(() => _ready = true);
  }

  /// The palette of the mode chosen in Settings, or null to follow the phone.
  /// Read straight from storage because the app's own providers aren't up yet.
  KamPalette? _savedPalette(SharedPreferences prefs) {
    var mode = AppThemeMode.dark.name;
    try {
      final settings = jsonDecode(prefs.getString('user_settings_v1') ?? '{}');
      mode = (settings as Map)['themeMode'] as String? ?? mode;
    } on FormatException {
      // Unreadable settings fall back to the default mode, as the app does.
    }
    if (mode == AppThemeMode.system.name) return null;
    return Appearance.load(prefs).palette(
      mode == AppThemeMode.light.name ? Brightness.light : Brightness.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_ready) const ProviderScope(child: KamApp()),
          if (!_splashDone)
            AnimatedSplash(
              ready: _ready,
              palette: _splashPalette,
              onDone: () => setState(() => _splashDone = true),
            ),
        ],
      ),
    );
  }
}

class KamApp extends ConsumerWidget {
  const KamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);

    return MaterialApp.router(
      title: 'كام',
      debugShowCheckedModeBanner: false,
      theme: ref.watch(lightThemeProvider),
      darkTheme: ref.watch(darkThemeProvider),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      },
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: settings.language == AppLanguage.arabic
          ? const Locale('ar')
          : const Locale('en'),
    );
  }
}
