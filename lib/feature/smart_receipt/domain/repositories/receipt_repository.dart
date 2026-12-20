import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Saved receipts. Every method returns a [Result] and never throws.
abstract interface class ReceiptRepository {
  Future<Result<void>> addReceipt(ResepItem receipt);
  Future<Result<List<ResepItem>>> getAllReceipts();

  /// The receipt with this id, or a null value when there is none.
  Future<Result<ResepItem?>> getReceiptById(int id);
  Future<Result<void>> updateReceipt(ResepItem receipt);
  Future<Result<void>> deleteReceipt(int id);
}
