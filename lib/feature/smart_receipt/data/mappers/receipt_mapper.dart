import 'package:smart_receipt/core/ui/category_icons.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Colour for stored categories that have none (Material grey 500).
const int kUnknownCategoryColor = 0xFF9E9E9E;

/// Reads the Isar models written by app versions without accounts, for the
/// legacy migration. The only place that knows that layout, including its
/// icon code points and the old "Other" placeholder.
class ReceiptMapper {
  const ReceiptMapper._();

  static ResepItem toEntity(ResepItemModel model) => ResepItem(
    id: '${model.id}',
    title: model.title,
    price: model.price,
    category: categoryToEntity(model.category),
    dateTime: model.dateTime,
    description: model.description,
    isIncome: model.isIncome,
  );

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
}
