import 'package:smart_receipt/core/ui/category_icons.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Colour for stored categories that have none (Material grey 500).
const int kUnknownCategoryColor = 0xFF9E9E9E;

/// Converts between the Isar models and the domain entities.
///
/// The domain never sees Isar types; this is the only place that knows the
/// stored layout, including data written by earlier app versions.
class ReceiptMapper {
  const ReceiptMapper._();

  static ResepItem toEntity(ResepItemModel model) => ResepItem(
    id: model.id,
    title: model.title,
    price: model.price,
    category: categoryToEntity(model.category),
    dateTime: model.dateTime,
    description: model.description,
    isIncome: model.isIncome,
  );

  /// Builds a model to store. A null [ResepItem.id] lets Isar assign one.
  static ResepItemModel toModel(ResepItem entity) {
    final model = ResepItemModel()
      ..title = entity.title
      ..price = entity.price
      ..category = categoryToModel(entity.category)
      ..dateTime = entity.dateTime
      ..description = entity.description
      ..isIncome = entity.isIncome ?? false;
    final id = entity.id;
    if (id != null) model.id = id;
    return model;
  }

  static Category categoryToEntity(CategoryModel model) {
    // Records saved by the old "add manually" sheet used a placeholder
    // category named "Other"; show them as the real "Other Expense".
    if (model.name == AppCategories.legacyOtherName) {
      return AppCategories.otherExpense;
    }
    final builtIn = AppCategories.byName(model.name);
    return Category(
      name: model.name ?? 'Unnamed',
      iconKey:
          builtIn?.iconKey ??
          CategoryIcons.keyForCodePoint(model.iconCodePoint),
      colorValue: model.colorValue ?? kUnknownCategoryColor,
      description: model.description ?? '',
    );
  }

  static CategoryModel categoryToModel(Category category) => CategoryModel()
    ..name = category.name
    ..iconCodePoint = CategoryIcons.forKey(category.iconKey).codePoint
    ..colorValue = category.colorValue
    ..description = category.description;
}
