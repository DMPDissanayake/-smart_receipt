import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

/// One receipt by id. A missing receipt is a [ValidationFailure].
class GetReceiptById implements UseCase<ResepItem, String> {
  final ReceiptRepository _repository;
  const GetReceiptById(this._repository);

  static const notFound = ValidationFailure(
    code: 'receipt_not_found',
    userMessage: 'Item not found',
  );

  @override
  Future<Result<ResepItem>> call(String id) async {
    final result = await _repository.getReceiptById(id);
    return switch (result) {
      Success(value: final receipt?) => Success(receipt),
      Success() => const Err(notFound),
      Err(:final failure) => Err(failure),
    };
  }
}
