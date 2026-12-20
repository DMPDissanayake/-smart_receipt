import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

/// All saved receipts, newest first.
class GetAllReceipts implements UseCase<List<ResepItem>, NoParams> {
  final ReceiptRepository _repository;
  const GetAllReceipts(this._repository);

  @override
  Future<Result<List<ResepItem>>> call(NoParams params) =>
      _repository.getAllReceipts();
}
