import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_image_picker_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_image_repository.dart';

class ReceiptImageRepositoryImpl
    with RepositoryGuard
    implements ReceiptImageRepository {
  final ReceiptImagePickerDataSource _picker;
  ReceiptImageRepositoryImpl(this._picker);

  @override
  Future<Result<String?>> pickImage(ReceiptImageSource source) =>
      guard(() => _picker.pickImage(source));
}
