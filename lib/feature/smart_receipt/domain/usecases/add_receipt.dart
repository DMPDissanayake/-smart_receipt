import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

/// Saves a new receipt.
class AddReceipt implements UseCase<void, ResepItem> {
  final ReceiptRepository _repository;
  const AddReceipt(this._repository);

  @override
  Future<Result<void>> call(ResepItem receipt) =>
      _repository.addReceipt(receipt);
}
