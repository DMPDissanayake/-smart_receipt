import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';

class ReceiptAiRepositoryImpl
    with RepositoryGuard
    implements ReceiptAiRepository {
  final ReceiptRemoteDataSource _remote;
  ReceiptAiRepositoryImpl(this._remote);

  @override
  Future<Result<ResepItem>> scanImage(String imagePath) =>
      guard(() => _remote.scanImage(imagePath));

  @override
  Future<Result<ResepItem>> parseText(String text) =>
      guard(() => _remote.parseText(text));
}
