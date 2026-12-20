import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category_matcher.dart';

/// The built-in categories. Pure Dart, so the AI prompts, the matcher and the
/// UI all read the same single list.
class AppCategories {
  AppCategories._();

  static const List<Category> incomeCategories = [
    Category(
      name: 'Salary / Wages',
      iconKey: 'salary',
      colorValue: 0xFF10B981,
      description: 'Emerald Green (Primary income)',
    ),
    Category(
      name: 'Business / Freelance',
      iconKey: 'business',
      colorValue: 0xFF0D9488,
      description: 'Teal Green',
    ),
    Category(
      name: 'Investments / Dividends',
      iconKey: 'investments',
      colorValue: 0xFF059669,
      description: 'Deep Forest Green',
    ),
    Category(
      name: 'Gifts / Allowance',
      iconKey: 'gifts',
      colorValue: 0xFF34D399,
      description: 'Mint Green',
    ),
    Category(
      name: 'Other Income',
      iconKey: 'otherIncome',
      colorValue: 0xFF14B8A6,
      description: 'Aqua Green',
    ),
  ];

  static const List<Category> expenseCategories = [
    Category(
      name: 'Groceries / Supermarket',
      iconKey: 'groceries',
      colorValue: 0xFFF59E0B,
      description: 'Amber / Orange',
    ),
    Category(
      name: 'Dining & Food',
      iconKey: 'dining',
      colorValue: 0xFFEF4444,
      description: 'Crimson Red',
    ),
    Category(
      name: 'Transportation & Fuel',
      iconKey: 'transportation',
      colorValue: 0xFF3B82F6,
      description: 'Electric Blue',
    ),
    Category(
      name: 'Bills & Utilities',
      iconKey: 'bills',
      colorValue: 0xFF6366F1,
      description: 'Indigo / Slate',
    ),
    Category(
      name: 'Shopping & Clothing',
      iconKey: 'shopping',
      colorValue: 0xFFEC4899,
      description: 'Pink',
    ),
    Category(
      name: 'Entertainment & Leisure',
      iconKey: 'entertainment',
      colorValue: 0xFF8B5CF6,
      description: 'Soft Purple',
    ),
    Category(
      name: 'Health & Medical',
      iconKey: 'health',
      colorValue: 0xFF06B6D4,
      description: 'Cyan',
    ),
    Category(
      name: 'Travel & Holidays',
      iconKey: 'travel',
      colorValue: 0xFF14B8A6,
      description: 'Teal',
    ),
    otherExpense,
  ];

  /// Default expense category for anything that can't be matched.
  static const Category otherExpense = Category(
    name: 'Other Expense',
    iconKey: 'otherExpense',
    colorValue: 0xFF64748B,
    description: 'Slate Grey',
  );

  /// Names of the expense categories, in display order.
  static List<String> get expenseCategoryNames => [
    for (final category in expenseCategories) category.name,
  ];

  /// Name the "add manually" sheet saved before "Other Expense" existed.
  static const String legacyOtherName = 'Other';

  /// The built-in category (income or expense) with exactly this [name].
  static Category? byName(String? name) {
    for (final category in [...expenseCategories, ...incomeCategories]) {
      if (category.name == name) return category;
    }
    return null;
  }

  /// The category for a stored name: the built-in one with that exact name,
  /// "Other Expense" for the legacy "Other", otherwise the closest expense
  /// category (see [matchExpenseCategory]).
  static Category resolve(String? name) {
    if (name == legacyOtherName) return otherExpense;
    return byName(name) ?? matchExpenseCategory(name);
  }

  /// Extra single words the AI or the user may use for a category.
  static const Map<String, Set<String>> expenseAliases = {
    'Groceries / Supermarket': {'grocery', 'supermarket'},
    'Dining & Food': {'restaurant', 'restaurants', 'dining out', 'meal'},
    'Transportation & Fuel': {'transport', 'petrol', 'taxi'},
    'Bills & Utilities': {'bill', 'utility'},
    'Shopping & Clothing': {'clothes', 'apparel'},
    'Entertainment & Leisure': {'movies', 'fun'},
    'Health & Medical': {'healthcare', 'pharmacy', 'medicine'},
    'Travel & Holidays': {'holiday', 'vacation'},
    'Other Expense': {'other', 'misc', 'miscellaneous', 'expense'},
  };

  static const CategoryMatcher _expenseMatcher = CategoryMatcher(
    categories: expenseCategories,
    fallback: otherExpense,
    aliases: expenseAliases,
  );

  /// Matches a category name (e.g. from the AI) to an expense category.
  ///
  /// Tolerates case, spacing, quotes, trailing punctuation, "and" for "&",
  /// reordered parts and common single-word aliases (see [CategoryMatcher]).
  /// Anything else, including null or empty input, is [otherExpense].
  static Category matchExpenseCategory(String? name) =>
      _expenseMatcher.match(name);
}
