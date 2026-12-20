import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Turns a receipt photo or a spoken description into a [ResepItem].
abstract interface class ReceiptAiRepository {
  Future<Result<ResepItem>> scanImage(String imagePath);
  Future<Result<ResepItem>> parseText(String text);
}
