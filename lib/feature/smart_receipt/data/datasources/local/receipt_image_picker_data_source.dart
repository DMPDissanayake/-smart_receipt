import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';

/// Takes or picks a receipt photo. Throws [PermissionException] when access
/// to the camera or photos is denied.
abstract interface class ReceiptImagePickerDataSource {
  /// The image's file path, or null when the user cancels.
  Future<String?> pickImage(ReceiptImageSource source);
}

class ImagePickerDataSource implements ReceiptImagePickerDataSource {
  /// Error codes image_picker uses when the user has denied access.
  static const Set<String> deniedCodes = {
    'camera_access_denied',
    'photo_access_denied',
  };

  final ImagePicker _picker;
  ImagePickerDataSource([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  @override
  Future<String?> pickImage(ReceiptImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          ReceiptImageSource.camera => ImageSource.camera,
          ReceiptImageSource.gallery => ImageSource.gallery,
        },
        imageQuality: 70,
      );
      return file?.path;
    } on PlatformException catch (error) {
      if (deniedCodes.contains(error.code)) {
        throw PermissionException('Access denied: ${error.code}', cause: error);
      }
      rethrow;
    }
  }
}
