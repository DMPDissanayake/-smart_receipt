import 'package:isar/isar.dart';
import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

class ReceiptRepositoryImpl with RepositoryGuard implements ReceiptRepository {
  final ReceiptLocalDataSource _local;
  @override
  final AppLogger logger;

  ReceiptRepositoryImpl(this._local, {this.logger = const AppLogger()});

  @override
  Future<Result<void>> addReceipt(ResepItem receipt) => guard(() {
    // New entries are always expenses and get a fresh id.
    final model = ReceiptMapper.toModel(receipt)
      ..id = Isar.autoIncrement
      ..isIncome = false;
    return _local.put(model);
  });

  @override
  Future<Result<List<ResepItem>>> getAllReceipts() => guard(() async {
    final models = await _local.getAll();
    return models.map(ReceiptMapper.toEntity).toList();
  });

  @override
  Future<Result<ResepItem?>> getReceiptById(int id) => guard(() async {
    final model = await _local.getById(id);
    return model == null ? null : ReceiptMapper.toEntity(model);
  });

  @override
  Future<Result<void>> updateReceipt(ResepItem receipt) =>
      guard(() => _local.put(ReceiptMapper.toModel(receipt)));

  @override
  Future<Result<void>> deleteReceipt(int id) => guard(() => _local.delete(id));
}
