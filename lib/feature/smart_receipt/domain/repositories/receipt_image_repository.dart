import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';

/// Lets the user take or choose a receipt photo.
abstract interface class ReceiptImageRepository {
  /// The picked image's file path, or a null value when the user cancels.
  Future<Result<String?>> pickImage(ReceiptImageSource source);
}
