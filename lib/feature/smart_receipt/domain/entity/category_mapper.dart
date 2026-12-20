import 'package:flutter/material.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';
import 'package:smart_receipt/utils/app_categories.dart';
import 'package:smart_receipt/utils/category_icons.dart';

Category categoryModelToEntity(CategoryModel model) {
  // Records saved by the old "add manually" sheet used a placeholder
  // category named "Other"; show them as the real "Other Expense".
  if (model.name == AppCategories.legacyOtherName) {
    return AppCategories.otherExpense;
  }
  return Category(
    name: model.name ?? 'Unnamed',
    // Resolved to a compile-time constant icon; never IconData(codePoint),
    // which breaks icon tree-shaking in release builds.
    icon: CategoryIcons.resolve(
      name: model.name,
      codePoint: model.iconCodePoint,
    ),
    color: model.colorValue != null ? Color(model.colorValue!) : Colors.grey,
    description: model.description ?? '',
  );
}
