import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/ensure_verified_user.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';

/// Reads a receipt photo (by file path) with AI. Only for a signed-in,
/// verified user: the photo leaves the device and each request costs money.
class ScanReceiptImage implements UseCase<ResepItem, String> {
  final ReceiptAiRepository _repository;
  final EnsureVerifiedUser _ensureVerifiedUser;
  const ScanReceiptImage(this._repository, this._ensureVerifiedUser);

  @override
  Future<Result<ResepItem>> call(String imagePath) async {
    final verified = await _ensureVerifiedUser(const NoParams());
    if (verified.failureOrNull() case final failure?) return Err(failure);
    return _repository.scanImage(imagePath);
  }
}
