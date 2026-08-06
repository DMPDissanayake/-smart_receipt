import 'package:flutter/material.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';

Category categoryModelToEntity(CategoryModel model) {
  return Category(
    name: model.name ?? 'Unnamed',
    icon: model.iconCodePoint != null
        ? IconData(model.iconCodePoint!, fontFamily: 'MaterialIcons')
        : Icons.category,
    color: model.colorValue != null ? Color(model.colorValue!) : Colors.grey,
    description: model.description ?? '',
  );
}
