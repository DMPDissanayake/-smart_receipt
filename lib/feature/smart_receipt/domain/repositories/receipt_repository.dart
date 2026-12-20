import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

abstract class ReceiptRepository {
  Future<void> addReceipt(ResepItem receipt);
  Future<List<ResepItem>> getAllReceipts();
  Future<ResepItem?> getReceiptById(int id);
  Future<void> updateReceipt(ResepItem receipt);
  Future<void> deleteReceipt(int id);
}
