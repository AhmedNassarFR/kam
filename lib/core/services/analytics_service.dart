import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Service for recording Analytics events.
/// Handles fallback if Firebase Analytics is not initialized.
class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics}) : _analytics = analytics;

  final FirebaseAnalytics? _analytics;

  bool get _isAvailable => _analytics != null && Firebase.apps.isNotEmpty;

  /// Log screen view.
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    debugPrint('Analytics: Screen View -> $screenName');
    if (!_isAvailable) return;
    try {
      await _analytics!.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
    } catch (e) {
      debugPrint('Analytics error: $e');
    }
  }

  /// Log generic event.
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    debugPrint('Analytics: Event -> $name, Params: $parameters');
    if (!_isAvailable) return;
    try {
      await _analytics!.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e) {
      debugPrint('Analytics error: $e');
    }
  }

  /// Log transaction added.
  Future<void> logTransactionAdded({
    required String id,
    required double amount,
    required String kind,
    required String category,
  }) async {
    await logEvent(
      name: 'add_transaction',
      parameters: {
        'transaction_id': id,
        'amount': amount,
        'kind': kind,
        'category': category,
      },
    );
  }
}
