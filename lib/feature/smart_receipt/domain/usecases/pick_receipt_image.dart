import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_image_repository.dart';

/// Lets the user take or choose a receipt photo. Null means cancelled.
class PickReceiptImage implements UseCase<String?, ReceiptImageSource> {
  final ReceiptImageRepository _repository;
  const PickReceiptImage(this._repository);

  @override
  Future<Result<String?>> call(ReceiptImageSource source) =>
      _repository.pickImage(source);
}
