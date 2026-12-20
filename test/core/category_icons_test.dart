import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/ui/category_icons.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

void main() {
  test('every built-in category has a constant icon', () {
    for (final category in [
      ...AppCategories.incomeCategories,
      ...AppCategories.expenseCategories,
    ]) {
      expect(
        CategoryIcons.byKey.containsKey(category.iconKey),
        isTrue,
        reason: category.name,
      );
    }
  });

  test('forKey returns the fallback for unknown or missing keys', () {
    expect(CategoryIcons.forKey('dining'), Icons.restaurant_rounded);
    expect(CategoryIcons.forKey('nope'), CategoryIcons.fallback);
    expect(CategoryIcons.forKey(null), CategoryIcons.fallback);
  });

  test('keyForCodePoint resolves known stored code points', () {
    expect(
      CategoryIcons.keyForCodePoint(Icons.receipt_long.codePoint),
      'legacyReceipt',
    );
    expect(
      CategoryIcons.keyForCodePoint(Icons.restaurant_rounded.codePoint),
      'dining',
    );
  });

  test('keyForCodePoint falls back for unknown or missing code points', () {
    expect(CategoryIcons.keyForCodePoint(0x1), CategoryIcons.fallbackKey);
    expect(CategoryIcons.keyForCodePoint(null), CategoryIcons.fallbackKey);
  });
}
