import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_image_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';

/// In-memory receipts. Set [failure] to make every call fail with it.
class FakeReceiptRepository implements ReceiptRepository {
  final List<ResepItem> items;
  Failure? failure;
  int getAllCalls = 0;

  FakeReceiptRepository([List<ResepItem>? items]) : items = items ?? [];

  Result<T> _respond<T>(T Function() value) {
    final failure = this.failure;
    return failure == null ? Success(value()) : Err(failure);
  }

  @override
  Future<Result<List<ResepItem>>> getAllReceipts() async {
    getAllCalls++;
    return _respond(() => List.of(items));
  }

  @override
  Future<Result<void>> addReceipt(ResepItem receipt) async =>
      _respond(() => items.add(receipt));

  @override
  Future<Result<ResepItem?>> getReceiptById(int id) async => _respond(() {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  });

  @override
  Future<Result<void>> updateReceipt(ResepItem receipt) async => _respond(() {
    final index = items.indexWhere((item) => item.id == receipt.id);
    if (index >= 0) items[index] = receipt;
  });

  @override
  Future<Result<void>> deleteReceipt(int id) async =>
      _respond(() => items.removeWhere((item) => item.id == id));
}

class FakeSettingsRepository implements SettingsRepository {
  UserSettings settings;
  Failure? failure;

  FakeSettingsRepository([this.settings = UserSettings.defaults]);

  @override
  Future<Result<UserSettings>> getSettings() async {
    final failure = this.failure;
    return failure == null ? Success(settings) : Err(failure);
  }
}

/// Returns [result] for every call and records what it was asked.
class FakeReceiptAiRepository implements ReceiptAiRepository {
  Result<ResepItem> result;
  final List<String> scannedPaths = [];
  final List<String> parsedTexts = [];

  FakeReceiptAiRepository(this.result);

  @override
  Future<Result<ResepItem>> scanImage(String imagePath) async {
    scannedPaths.add(imagePath);
    return result;
  }

  @override
  Future<Result<ResepItem>> parseText(String text) async {
    parsedTexts.add(text);
    return result;
  }
}

class FakeReceiptImageRepository implements ReceiptImageRepository {
  Result<String?> result;
  ReceiptImageSource? lastSource;

  FakeReceiptImageRepository(this.result);

  @override
  Future<Result<String?>> pickImage(ReceiptImageSource source) async {
    lastSource = source;
    return result;
  }
}
