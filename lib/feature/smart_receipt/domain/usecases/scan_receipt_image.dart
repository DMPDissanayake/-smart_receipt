import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';

/// Reads a receipt photo (by file path) with AI.
class ScanReceiptImage implements UseCase<ResepItem, String> {
  final ReceiptAiRepository _repository;
  const ScanReceiptImage(this._repository);

  @override
  Future<Result<ResepItem>> call(String imagePath) =>
      _repository.scanImage(imagePath);
}
