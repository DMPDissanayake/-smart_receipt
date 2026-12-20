import 'package:flutter/material.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';
import 'package:smart_receipt/utils/category_icons.dart';

class AppCategories {
  AppCategories._();

  static final List<Category> incomeCategories = [
    const Category(
      name: 'Salary / Wages',
      icon: CategoryIcons.salary,
      color: Color(0xFF10B981),
      description: 'Emerald Green (Primary income)',
    ),
    const Category(
      name: 'Business / Freelance',
      icon: CategoryIcons.business,
      color: Color(0xFF0D9488),
      description: 'Teal Green',
    ),
    const Category(
      name: 'Investments / Dividends',
      icon: CategoryIcons.investments,
      color: Color(0xFF059669),
      description: 'Deep Forest Green',
    ),
    const Category(
      name: 'Gifts / Allowance',
      icon: CategoryIcons.gifts,
      color: Color(0xFF34D399),
      description: 'Mint Green',
    ),
    const Category(
      name: 'Other Income',
      icon: CategoryIcons.otherIncome,
      color: Color(0xFF14B8A6),
      description: 'Aqua Green',
    ),
  ];

  static final List<Category> expenseCategories = [
    const Category(
      name: 'Groceries / Supermarket',
      icon: CategoryIcons.groceries,
      color: Color(0xFFF59E0B),
      description: 'Amber / Orange',
    ),
    const Category(
      name: 'Dining & Food',
      icon: CategoryIcons.dining,
      color: Color(0xFFEF4444),
      description: 'Crimson Red',
    ),
    const Category(
      name: 'Transportation & Fuel',
      icon: CategoryIcons.transportation,
      color: Color(0xFF3B82F6),
      description: 'Electric Blue',
    ),
    const Category(
      name: 'Bills & Utilities',
      icon: CategoryIcons.bills,
      color: Color(0xFF6366F1),
      description: 'Indigo / Slate',
    ),
    const Category(
      name: 'Shopping & Clothing',
      icon: CategoryIcons.shopping,
      color: Color(0xFFEC4899),
      description: 'Pink',
    ),
    const Category(
      name: 'Entertainment & Leisure',
      icon: CategoryIcons.entertainment,
      color: Color(0xFF8B5CF6),
      description: 'Soft Purple',
    ),
    const Category(
      name: 'Health & Medical',
      icon: CategoryIcons.health,
      color: Color(0xFF06B6D4),
      description: 'Cyan',
    ),
    const Category(
      name: 'Travel & Holidays',
      icon: CategoryIcons.travel,
      color: Color(0xFF14B8A6),
      description: 'Teal',
    ),
    otherExpense,
  ];

  /// Default expense category for anything that can't be matched.
  static const Category otherExpense = Category(
    name: 'Other Expense',
    icon: CategoryIcons.otherExpense,
    color: Color(0xFF64748B),
    description: 'Slate Grey',
  );

  /// Name the "add manually" sheet saved before "Other Expense" existed.
  static const String legacyOtherName = 'Other';

  /// Matches a category name (e.g. from the AI) to an expense category.
  ///
  /// Matching is exact after trimming, collapsing whitespace and ignoring
  /// case. Anything else, including null or empty input, is [otherExpense].
  static Category matchExpenseCategory(String? name) {
    final wanted = _normalize(name);
    if (wanted.isEmpty) return otherExpense;
    for (final category in expenseCategories) {
      if (_normalize(category.name) == wanted) return category;
    }
    return otherExpense;
  }

  static String _normalize(String? value) =>
      (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
