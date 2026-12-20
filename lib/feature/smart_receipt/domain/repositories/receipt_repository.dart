import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Saved receipts. Every method returns a [Result] and never throws.
///
/// Receipts belong to the signed-in user; every call fails with
/// `notSignedIn` when nobody is signed in.
abstract interface class ReceiptRepository {
  Future<Result<void>> addReceipt(ResepItem receipt);
  Future<Result<List<ResepItem>>> getAllReceipts();

  /// All receipts, newest first, again after every change (including
  /// changes made on another device). Failures arrive as [Err] values.
  Stream<Result<List<ResepItem>>> watchReceipts();

  /// The receipt with this id, or a null value when there is none.
  Future<Result<ResepItem?>> getReceiptById(String id);
  Future<Result<void>> updateReceipt(ResepItem receipt);
  Future<Result<void>> deleteReceipt(String id);
}
