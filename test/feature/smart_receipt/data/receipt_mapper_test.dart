import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/ui/category_icons.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

void main() {
  group('categoryToEntity', () {
    test('maps saved data with an unknown icon to the fallback icon', () {
      final model = CategoryModel()
        ..name = 'Something old'
        ..iconCodePoint = 0x1
        ..colorValue = 0xFF000000;
      final category = ReceiptMapper.categoryToEntity(model);
      expect(category.name, 'Something old');
      expect(category.iconKey, CategoryIcons.fallbackKey);
      expect(category.colorValue, 0xFF000000);
    });

    test('maps the legacy "Other" placeholder to Other Expense', () {
      final model = CategoryModel()
        ..name = 'Other'
        ..iconCodePoint = Icons.receipt_long.codePoint;
      expect(ReceiptMapper.categoryToEntity(model), AppCategories.otherExpense);
    });

    test('resolves a known code point when the name is unknown', () {
      final model = CategoryModel()
        ..name = 'Renamed category'
        ..iconCodePoint = Icons.receipt_long.codePoint;
      expect(ReceiptMapper.categoryToEntity(model).iconKey, 'legacyReceipt');
    });

    test('uses safe defaults when every field is missing', () {
      final category = ReceiptMapper.categoryToEntity(CategoryModel());
      expect(category.name, 'Unnamed');
      expect(category.iconKey, CategoryIcons.fallbackKey);
      expect(category.colorValue, kUnknownCategoryColor);
      expect(category.description, '');
    });
  });

  group('receipt round trip', () {
    test('entity -> model -> entity keeps every field', () {
      final entity = ResepItem(
        id: 7,
        title: 'Keells Super',
        price: 2450.5,
        category: AppCategories.expenseCategories.first,
        dateTime: DateTime(2026, 12, 18),
        description: 'weekly shop',
        isIncome: false,
      );
      final model = ReceiptMapper.toModel(entity);
      expect(model.id, 7);
      expect(
        model.category.iconCodePoint,
        CategoryIcons.forKey('groceries').codePoint,
      );
      expect(ReceiptMapper.toEntity(model), entity);
    });

    test('a null id is left for Isar to assign; isIncome defaults false', () {
      final model = ReceiptMapper.toModel(
        ResepItem(
          title: 'x',
          price: 1,
          category: AppCategories.otherExpense,
          dateTime: DateTime(2026),
        ),
      );
      expect(model.id, ResepItemModel().id);
      expect(model.isIncome, isFalse);
    });
  });
}
