import 'package:isar/isar.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/isar_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

class ReceiptRepositoryImpl implements ReceiptRepository {
  final IsarService isarService;

  ReceiptRepositoryImpl(this.isarService);

  @override
  Future<Result<void>> addReceipt(ResepItem receipt) => _guard(() async {
    // New entries are always expenses and get a fresh id.
    final model = ReceiptMapper.toModel(receipt)
      ..id = Isar.autoIncrement
      ..isIncome = false;
    await isarService.saveTransaction(model);
  });

  @override
  Future<Result<List<ResepItem>>> getAllReceipts() => _guard(() async {
    final models = await isarService.getAllTransactions();
    return models.map(ReceiptMapper.toEntity).toList();
  });

  @override
  Future<Result<ResepItem?>> getReceiptById(int id) => _guard(() async {
    final model = await isarService.getTransactionById(id);
    return model == null ? null : ReceiptMapper.toEntity(model);
  });

  @override
  Future<Result<void>> updateReceipt(ResepItem receipt) => _guard(
    () => isarService.updateTransaction(ReceiptMapper.toModel(receipt)),
  );

  @override
  Future<Result<void>> deleteReceipt(int id) =>
      _guard(() => isarService.deleteTransaction(id));

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Object catch (error) {
      return Err(DatabaseFailure(technicalMessage: '$error'));
    }
  }
}
