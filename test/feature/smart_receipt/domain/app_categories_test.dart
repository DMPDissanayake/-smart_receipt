import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

void main() {
  group('AppCategories.matchExpenseCategory', () {
    test('matches an exact category name', () {
      expect(
        AppCategories.matchExpenseCategory('Dining & Food').name,
        'Dining & Food',
      );
    });

    test('ignores case and extra whitespace', () {
      expect(
        AppCategories.matchExpenseCategory('  health   &   MEDICAL ').name,
        'Health & Medical',
      );
    });

    test('returns Other Expense when the AI says Other Expense', () {
      expect(
        AppCategories.matchExpenseCategory('Other Expense'),
        AppCategories.otherExpense,
      );
    });

    test('falls back to Other Expense, not Travel & Holidays', () {
      for (final input in [null, '', 'Pet supplies', 'Food', 'Travel']) {
        expect(
          AppCategories.matchExpenseCategory(input),
          AppCategories.otherExpense,
          reason: 'input: $input',
        );
      }
    });

    test('Other Expense is a listed expense category', () {
      expect(
        AppCategories.expenseCategories,
        contains(AppCategories.otherExpense),
      );
    });
  });

  group('AppCategories.byName', () {
    test('finds income and expense categories by exact name', () {
      expect(AppCategories.byName('Other Income')?.iconKey, 'otherIncome');
      expect(AppCategories.byName('Dining & Food')?.iconKey, 'dining');
      expect(AppCategories.byName('dining & food'), isNull);
      expect(AppCategories.byName(null), isNull);
    });
  });
}
