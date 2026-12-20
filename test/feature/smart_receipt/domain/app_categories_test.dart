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

    // "Food" and "Travel" used to fall back here; they are aliases now
    // (see the probe samples below), so this uses truly unknown names.
    test('falls back to Other Expense, not Travel & Holidays', () {
      for (final input in [null, '', '   ', 'Pet supplies', 'Charity', '???']) {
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

  group('probe samples from the analysis report', () {
    // The 22 sample AI outputs from the report's category probe. Before this
    // change, 13 returned Other Expense; only "Other" should.
    const expected = {
      'Groceries / Supermarket': 'Groceries / Supermarket',
      'Groceries/Supermarket': 'Groceries / Supermarket',
      'Groceries': 'Groceries / Supermarket',
      'Dining & Food': 'Dining & Food',
      'Dining and Food': 'Dining & Food',
      'Food & Dining': 'Dining & Food',
      'transportation & fuel': 'Transportation & Fuel',
      'Transportation and Fuel': 'Transportation & Fuel',
      'Fuel': 'Transportation & Fuel',
      'Bills & Utilities': 'Bills & Utilities',
      'Utilities': 'Bills & Utilities',
      'Shopping & Clothing': 'Shopping & Clothing',
      'Shopping': 'Shopping & Clothing',
      'Entertainment & Leisure': 'Entertainment & Leisure',
      'Health & Medical': 'Health & Medical',
      'Medical': 'Health & Medical',
      'Travel & Holidays': 'Travel & Holidays',
      'Travel': 'Travel & Holidays',
      'Other Expense': 'Other Expense',
      'Other': 'Other Expense',
      '"Dining & Food"': 'Dining & Food',
      'Dining & Food.': 'Dining & Food',
    };

    test('there are 22 samples', () => expect(expected, hasLength(22)));

    expected.forEach((input, category) {
      test('"$input" -> $category', () {
        expect(AppCategories.matchExpenseCategory(input).name, category);
      });
    });
  });

  group('normalization and aliases', () {
    test('curly quotes, extra punctuation and spacing are ignored', () {
      for (final input in [
        '\u201CBills & Utilities\u201D',
        "'Health & Medical'!",
        '  shopping   AND clothing ;',
        'Groceries  /  Supermarket',
      ]) {
        expect(
          AppCategories.matchExpenseCategory(input),
          isNot(AppCategories.otherExpense),
          reason: input,
        );
      }
    });

    test('reversed parts match', () {
      expect(
        AppCategories.matchExpenseCategory('Holidays & Travel').name,
        'Travel & Holidays',
      );
      expect(
        AppCategories.matchExpenseCategory('Supermarket / Groceries').name,
        'Groceries / Supermarket',
      );
    });

    test('extra aliases match', () {
      expect(
        AppCategories.matchExpenseCategory('Pharmacy').name,
        'Health & Medical',
      );
      expect(
        AppCategories.matchExpenseCategory('Restaurant').name,
        'Dining & Food',
      );
      expect(
        AppCategories.matchExpenseCategory('Petrol').name,
        'Transportation & Fuel',
      );
    });

    test('parts that point to different categories fall back', () {
      expect(
        AppCategories.matchExpenseCategory('Food & Fuel'),
        AppCategories.otherExpense,
      );
      expect(
        AppCategories.matchExpenseCategory('Groceries & Pets'),
        AppCategories.otherExpense,
      );
    });

    test('every alias belongs to an existing expense category', () {
      for (final name in AppCategories.expenseAliases.keys) {
        expect(AppCategories.expenseCategoryNames, contains(name));
      }
    });
  });

  test('resolve: exact name, legacy Other, then the closest match', () {
    expect(
      AppCategories.resolve('Salary / Wages'),
      AppCategories.incomeCategories.first,
    );
    expect(AppCategories.resolve('Other'), AppCategories.otherExpense);
    expect(AppCategories.resolve('fuel').name, 'Transportation & Fuel');
    expect(AppCategories.resolve(null), AppCategories.otherExpense);
  });
}
