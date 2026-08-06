import 'package:flutter/material.dart';

/// Utility for resolving a stored icon code-point string back to an [IconData].
///
/// Flutter's release tree-shaker requires all [IconData] instances to be
/// compile-time constants. Since category icons are persisted as integer
/// strings (e.g. "57344"), we must resolve them via this lookup map whose
/// values ARE compile-time constants (the [Icons.*] fields).
///
/// Every icon used in [CategorySeederService] MUST be present here.
/// When adding a new seeded icon, add its entry to [_kIconMap] too.
abstract final class IconResolver {
  /// Resolve a stored code-point string to a constant [IconData].
  ///
  /// Falls back to [Icons.category_rounded] when the code-point is unknown
  /// or the string cannot be parsed.
  static IconData fromCodePointString(String? raw) {
    if (raw == null) return Icons.category_rounded;
    final codePoint = int.tryParse(raw);
    if (codePoint == null) return Icons.category_rounded;
    return _kIconMap[codePoint] ?? Icons.category_rounded;
  }

  /// Map of every material icon code-point used in the app to its constant.
  ///
  /// Keys are derived at runtime from [Icons.*].codePoint so they always
  /// match what [CategorySeederService] stored. Values are compile-time
  /// constants — safe for release tree-shaking.
  static final Map<int, IconData> _kIconMap = {
    // ── Expense categories ───────────────────────────────────────────────────
    Icons.electrical_services.codePoint: Icons.electrical_services,
    Icons.water_drop.codePoint: Icons.water_drop,
    Icons.local_fire_department.codePoint: Icons.local_fire_department,
    Icons.wifi.codePoint: Icons.wifi,
    Icons.phone_android.codePoint: Icons.phone_android,
    Icons.home.codePoint: Icons.home,
    Icons.account_balance.codePoint: Icons.account_balance,
    Icons.shopping_cart.codePoint: Icons.shopping_cart,
    Icons.restaurant.codePoint: Icons.restaurant,
    Icons.coffee.codePoint: Icons.coffee,
    Icons.directions_bus.codePoint: Icons.directions_bus,
    Icons.local_gas_station.codePoint: Icons.local_gas_station,
    Icons.car_repair.codePoint: Icons.car_repair,
    Icons.health_and_safety.codePoint: Icons.health_and_safety,
    Icons.medication.codePoint: Icons.medication,
    Icons.medical_services.codePoint: Icons.medical_services,
    Icons.school.codePoint: Icons.school,
    Icons.checkroom.codePoint: Icons.checkroom,
    Icons.shopping_bag.codePoint: Icons.shopping_bag,
    Icons.movie.codePoint: Icons.movie,
    Icons.flight.codePoint: Icons.flight,
    Icons.subscriptions.codePoint: Icons.subscriptions,
    Icons.security.codePoint: Icons.security,
    Icons.savings.codePoint: Icons.savings,
    Icons.volunteer_activism.codePoint: Icons.volunteer_activism,
    Icons.family_restroom.codePoint: Icons.family_restroom,
    Icons.child_care.codePoint: Icons.child_care,
    Icons.pets.codePoint: Icons.pets,
    Icons.account_balance_wallet.codePoint: Icons.account_balance_wallet,
    Icons.home_repair_service.codePoint: Icons.home_repair_service,
    Icons.chair.codePoint: Icons.chair,
    Icons.devices.codePoint: Icons.devices,
    Icons.spa.codePoint: Icons.spa,
    Icons.fitness_center.codePoint: Icons.fitness_center,
    Icons.sports_soccer.codePoint: Icons.sports_soccer,
    Icons.more_horiz.codePoint: Icons.more_horiz,

    // ── Income categories ────────────────────────────────────────────────────
    Icons.payments.codePoint: Icons.payments,
    Icons.laptop.codePoint: Icons.laptop,
    Icons.business.codePoint: Icons.business,
    Icons.trending_up.codePoint: Icons.trending_up,
    Icons.card_giftcard.codePoint: Icons.card_giftcard,
    Icons.emoji_events.codePoint: Icons.emoji_events,
    Icons.undo.codePoint: Icons.undo,
    Icons.home_work.codePoint: Icons.home_work,
    Icons.work_outline.codePoint: Icons.work_outline,

    // ── Fallback ─────────────────────────────────────────────────────────────
    Icons.category_rounded.codePoint: Icons.category_rounded,
  };
}
