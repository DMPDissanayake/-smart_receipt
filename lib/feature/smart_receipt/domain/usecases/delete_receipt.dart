import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

/// Deletes the receipt with the given id.
class DeleteReceipt implements UseCase<void, String> {
  final ReceiptRepository _repository;
  const DeleteReceipt(this._repository);

  @override
  Future<Result<void>> call(String id) => _repository.deleteReceipt(id);
}
