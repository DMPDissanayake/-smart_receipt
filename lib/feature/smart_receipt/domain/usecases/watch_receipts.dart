import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

/// The signed-in user's receipts, newest first, updated live.
class WatchReceipts {
  final ReceiptRepository _repository;
  const WatchReceipts(this._repository);

  Stream<Result<List<ResepItem>>> call() => _repository.watchReceipts();
}
