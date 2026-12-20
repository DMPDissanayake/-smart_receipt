import 'package:isar/isar.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/isar_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

class ReceiptRepositoryImpl implements ReceiptRepository {
  final IsarService isarService;

  ReceiptRepositoryImpl(this.isarService);

  @override
  Future<void> addReceipt(ResepItem receipt) async {
    // New entries are always expenses and get a fresh id.
    final model = ReceiptMapper.toModel(receipt)
      ..id = Isar.autoIncrement
      ..isIncome = false;
    await isarService.saveTransaction(model);
  }

  @override
  Future<List<ResepItem>> getAllReceipts() async {
    final models = await isarService.getAllTransactions();
    return models.map(ReceiptMapper.toEntity).toList();
  }

  @override
  Future<ResepItem?> getReceiptById(int id) async {
    final model = await isarService.getTransactionById(id);
    return model == null ? null : ReceiptMapper.toEntity(model);
  }

  @override
  Future<void> updateReceipt(ResepItem receipt) async {
    await isarService.updateTransaction(ReceiptMapper.toModel(receipt));
  }

  @override
  Future<void> deleteReceipt(int id) async {
    await isarService.deleteTransaction(id);
  }
}
