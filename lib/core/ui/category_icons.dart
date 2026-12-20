import 'package:flutter/material.dart';

/// Constant icons for categories, looked up by a category's `iconKey`.
///
/// Icons must never be built at runtime with `IconData(codePoint)`: that
/// defeats icon-font tree-shaking and makes `flutter build --release` fail.
/// Every icon a category can show is a compile-time constant here.
class CategoryIcons {
  CategoryIcons._();

  /// Key used when a stored category can't be matched to a known icon.
  static const String fallbackKey = 'fallback';

  /// Shown when a stored category can't be matched to a known icon.
  static const IconData fallback = Icons.category_rounded;

  /// Every known icon, keyed by icon key.
  static const Map<String, IconData> byKey = {
    // Income
    'salary': Icons.payments_rounded,
    'business': Icons.work_rounded,
    'investments': Icons.trending_up_rounded,
    'gifts': Icons.card_giftcard_rounded,
    'otherIncome': Icons.account_balance_wallet_rounded,
    // Expense
    'groceries': Icons.shopping_cart_rounded,
    'dining': Icons.restaurant_rounded,
    'transportation': Icons.directions_car_rounded,
    'bills': Icons.receipt_long_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'entertainment': Icons.movie_rounded,
    'health': Icons.medical_services_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'otherExpense': Icons.more_horiz_rounded,
    // Icons earlier app versions saved that no built-in category uses.
    'legacyReceipt': Icons.receipt_long,
    'legacyCategory': Icons.category,
    fallbackKey: fallback,
  };

  /// The icon for [key], or [fallback] when the key is unknown.
  static IconData forKey(String? key) => byKey[key] ?? fallback;

  /// The key of the known icon with this stored [codePoint], or [fallbackKey].
  static String keyForCodePoint(int? codePoint) {
    if (codePoint == null) return fallbackKey;
    for (final entry in byKey.entries) {
      if (entry.value.codePoint == codePoint) return entry.key;
    }
    return fallbackKey;
  }
}
