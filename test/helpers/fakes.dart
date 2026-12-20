import 'dart:async';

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
/// [watchReceipts] emits the list on listen and after every change, like a
/// Firestore snapshot listener.
class FakeReceiptRepository implements ReceiptRepository {
  final List<ResepItem> items;
  final StreamController<Result<List<ResepItem>>> _changes =
      StreamController.broadcast();
  Failure? failure;
  int getAllCalls = 0;
  int watchCalls = 0;
  int activeWatchers = 0;
  int _nextId = 100;

  FakeReceiptRepository([List<ResepItem>? items]) : items = items ?? [];

  Result<T> _respond<T>(T Function() value) {
    final failure = this.failure;
    return failure == null ? Success(value()) : Err(failure);
  }

  Result<void> _write(void Function() change) {
    final result = _respond(change);
    if (result.isSuccess) _changes.add(Success(List.of(items)));
    return result;
  }

  /// Sends a failure to live listeners, like a broken snapshot listener.
  void failWatchers(Failure failure) => _changes.add(Err(failure));

  @override
  Future<Result<List<ResepItem>>> getAllReceipts() async {
    getAllCalls++;
    return _respond(() => List.of(items));
  }

  @override
  Stream<Result<List<ResepItem>>> watchReceipts() async* {
    watchCalls++;
    activeWatchers++;
    try {
      yield _respond(() => List.of(items));
      yield* _changes.stream;
    } finally {
      activeWatchers--;
    }
  }

  @override
  Future<Result<void>> addReceipt(ResepItem receipt) async => _write(
    () => items.add(
      ResepItem(
        id: receipt.id ?? '${_nextId++}',
        title: receipt.title,
        price: receipt.price,
        category: receipt.category,
        dateTime: receipt.dateTime,
        description: receipt.description,
        isIncome: receipt.isIncome,
      ),
    ),
  );

  @override
  Future<Result<ResepItem?>> getReceiptById(String id) async => _respond(() {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  });

  @override
  Future<Result<void>> updateReceipt(ResepItem receipt) async => _write(() {
    final index = items.indexWhere((item) => item.id == receipt.id);
    if (index >= 0) items[index] = receipt;
  });

  @override
  Future<Result<void>> deleteReceipt(String id) async =>
      _write(() => items.removeWhere((item) => item.id == id));
}

class FakeSettingsRepository implements SettingsRepository {
  static const named = UserSettings(monthlyBudget: 180000, userName: 'Ann Lee');

  UserSettings settings;
  Failure? failure;

  FakeSettingsRepository([this.settings = named]);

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
