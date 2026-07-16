import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kam/core/di/injection.dart';
import 'package:kam/main.dart';

void main() {
  setUp(() async {
    // Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});
    // Run initialization (handles Hive, SharedPreferences, GetIt, and Categories seeding)
    await initApp();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('KamApp smoke test — app renders without error',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: KamApp(),
      ),
    );
    // App should render without throwing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
