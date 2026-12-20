import 'package:flutter/material.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';
import 'package:smart_receipt/utils/category_icons.dart';

Category categoryModelToEntity(CategoryModel model) {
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
