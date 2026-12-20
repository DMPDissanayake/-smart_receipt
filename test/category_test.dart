import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_mapper.dart';
import 'package:smart_receipt/utils/app_categories.dart';
import 'package:smart_receipt/utils/category_icons.dart';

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

  group('CategoryIcons', () {
    test('every built-in category uses the icon in the const map', () {
      final all = [
        ...AppCategories.incomeCategories,
        ...AppCategories.expenseCategories,
      ];
      for (final category in all) {
        expect(
          CategoryIcons.byCategoryName[category.name],
          category.icon,
          reason: category.name,
        );
      }
      expect(CategoryIcons.byCategoryName.length, all.length);
    });

    test('resolves by name first', () {
      expect(
        CategoryIcons.resolve(name: 'Dining & Food', codePoint: 1),
        CategoryIcons.dining,
      );
    });

    test('resolves a known stored code point when the name is unknown', () {
      expect(
        CategoryIcons.resolve(
          name: 'Renamed category',
          codePoint: Icons.receipt_long.codePoint,
        ),
        Icons.receipt_long,
      );
    });

    test('falls back safely for unknown or missing data', () {
      expect(
        CategoryIcons.resolve(name: 'Unknown', codePoint: 0x1),
        CategoryIcons.fallback,
      );
      expect(CategoryIcons.resolve(), CategoryIcons.fallback);
    });
  });

  group('categoryModelToEntity', () {
    test('maps saved data with an unknown icon to the fallback icon', () {
      final model = CategoryModel()
        ..name = 'Something old'
        ..iconCodePoint = 0x1
        ..colorValue = 0xFF000000;
      final category = categoryModelToEntity(model);
      expect(category.name, 'Something old');
      expect(category.icon, CategoryIcons.fallback);
    });

    test('maps the legacy "Other" placeholder to Other Expense', () {
      final model = CategoryModel()
        ..name = 'Other'
        ..iconCodePoint = Icons.receipt_long.codePoint;
      expect(categoryModelToEntity(model), AppCategories.otherExpense);
    });
  });
}
