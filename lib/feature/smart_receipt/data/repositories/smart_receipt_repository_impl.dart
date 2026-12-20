import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/smart_receipt_repository.dart';
import '../datasources/isar_service.dart';

class ReceiptRepositoryImpl implements ReceiptRepository {
  final IsarService isarService;

  ReceiptRepositoryImpl(this.isarService);

  @override
  Future<void> addReceipt(ResepItem receipt) async {
    final model = ResepItemModel()
      ..title = receipt.title
      ..price = receipt.price
      ..category = (CategoryModel()
        ..name = receipt.category.name
        ..iconCodePoint = receipt.category.icon.codePoint
        ..colorValue = receipt.category.color.toARGB32()
        ..description = receipt.category.description)
      ..dateTime = receipt.dateTime
      ..isIncome = false;

    await isarService.saveTransaction(model);
  }

  @override
  Future<List<ResepItem>> getAllReceipts() async {
    final models = await isarService.getAllTransactions();
    return models
        .map(
          (m) => ResepItem(
            id: m.id,
            title: m.title,
            price: m.price,
            category: categoryModelToEntity(m.category),
            dateTime: m.dateTime,
            isIncome: m.isIncome,
          ),
        )
        .toList();
  }

  @override
  Future<ResepItem?> getReceiptById(int id) async {
    final model = await isarService.getTransactionById(id);
    if (model == null) return null;
    return ResepItem(
      id: model.id,
      title: model.title,
      price: model.price,
      category: categoryModelToEntity(model.category),
      dateTime: model.dateTime,
      isIncome: model.isIncome,
    );
  }

  @override
  Future<void> updateReceipt(ResepItem receipt) async {
    final model = ResepItemModel()
      ..id = receipt.id ?? 0
      ..title = receipt.title
      ..price = receipt.price
      ..category = (CategoryModel()
        ..name = receipt.category.name
        ..iconCodePoint = receipt.category.icon.codePoint
        ..colorValue = receipt.category.color.toARGB32()
        ..description = receipt.category.description)
      ..dateTime = receipt.dateTime
      ..isIncome = receipt.isIncome ?? false;

    await isarService.updateTransaction(model);
  }

  @override
  Future<void> deleteReceipt(int id) async {
    await isarService.deleteTransaction(id);
  }
}
