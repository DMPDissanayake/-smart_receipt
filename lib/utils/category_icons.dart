import 'package:flutter/material.dart';

/// Constant icons for categories.
///
/// Icons must never be built at runtime with `IconData(codePoint)`: that
/// defeats icon-font tree-shaking and makes `flutter build --release` fail.
/// Every icon a category can show is a compile-time constant here, and stored
/// data is resolved back to one of these constants with [resolve].
class CategoryIcons {
  CategoryIcons._();

  /// Shown when a stored category can't be matched to a known icon.
  static const IconData fallback = Icons.category_rounded;

  // Income
  static const IconData salary = Icons.payments_rounded;
  static const IconData business = Icons.work_rounded;
  static const IconData investments = Icons.trending_up_rounded;
  static const IconData gifts = Icons.card_giftcard_rounded;
  static const IconData otherIncome = Icons.account_balance_wallet_rounded;

  // Expense
  static const IconData groceries = Icons.shopping_cart_rounded;
  static const IconData dining = Icons.restaurant_rounded;
  static const IconData transportation = Icons.directions_car_rounded;
  static const IconData bills = Icons.receipt_long_rounded;
  static const IconData shopping = Icons.shopping_bag_rounded;
  static const IconData entertainment = Icons.movie_rounded;
  static const IconData health = Icons.medical_services_rounded;
  static const IconData travel = Icons.flight_takeoff_rounded;
  static const IconData otherExpense = Icons.more_horiz_rounded;

  /// Icon for each built-in category, keyed by category name.
  static const Map<String, IconData> byCategoryName = {
    'Salary / Wages': salary,
    'Business / Freelance': business,
    'Investments / Dividends': investments,
    'Gifts / Allowance': gifts,
    'Other Income': otherIncome,
    'Groceries / Supermarket': groceries,
    'Dining & Food': dining,
    'Transportation & Fuel': transportation,
    'Bills & Utilities': bills,
    'Shopping & Clothing': shopping,
    'Entertainment & Leisure': entertainment,
    'Health & Medical': health,
    'Travel & Holidays': travel,
    'Other Expense': otherExpense,
  };

  /// Icons that earlier app versions saved (as code points) which are not a
  /// built-in category's icon, e.g. the old "add manually" default.
  static const List<IconData> _legacyIcons = [
    Icons.receipt_long,
    Icons.category,
    fallback,
  ];

  /// Resolves a stored category to a constant icon.
  ///
  /// Tries the category [name] first, then matches the stored [codePoint]
  /// against the known constant icons, then returns [fallback].
  static IconData resolve({String? name, int? codePoint}) {
    final byName = name == null ? null : byCategoryName[name];
    if (byName != null) return byName;

    if (codePoint != null) {
      for (final icon in [...byCategoryName.values, ..._legacyIcons]) {
        if (icon.codePoint == codePoint) return icon;
      }
    }
    return fallback;
  }
}
