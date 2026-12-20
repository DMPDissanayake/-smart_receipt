import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:isar/isar.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/network/connectivity_checker.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_image_picker_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/settings_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_ai_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_image_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/settings_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';

ResepItem item({int? id, bool? isIncome}) => ResepItem(
  id: id,
  title: 'Keells',
  price: 10,
  category: AppCategories.otherExpense,
  dateTime: DateTime(2026, 12, 1),
  isIncome: isIncome,
);

/// In-memory local data source; throws [error] when set.
class FakeLocal implements ReceiptLocalDataSource {
  final Map<int, ResepItemModel> rows = {};
  Object? error;
  int _nextId = 1;

  void _check() {
    if (error case final e?) throw e;
  }

  @override
  Future<List<ResepItemModel>> getAll() async {
    _check();
    return rows.values.toList();
  }

  @override
  Future<ResepItemModel?> getById(int id) async {
    _check();
    return rows[id];
  }

  @override
  Future<void> put(ResepItemModel model) async {
    _check();
    if (model.id == Isar.autoIncrement) model.id = _nextId++;
    rows[model.id] = model;
  }

  @override
  Future<void> delete(int id) async {
    _check();
    rows.remove(id);
  }
}

class FakeRemote implements ReceiptRemoteDataSource {
  Object? error;
  @override
  Future<ResepItem> scanImage(String imagePath) async =>
      error == null ? item(id: 1) : throw error!;
  @override
  Future<ResepItem> parseText(String text) async =>
      error == null ? item(id: 2) : throw error!;
}

class FakeConnectivity implements ConnectivityChecker {
  bool online = true;
  @override
  Future<bool> get hasConnection async => online;
}

class FakeImagePicker extends ImagePicker {
  Object? error;
  String? path;
  ImageSource? lastSource;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    lastSource = source;
    if (error case final e?) throw e;
    return path == null ? null : XFile(path!);
  }
}

void main() {
  group('ReceiptRepositoryImpl', () {
    late FakeLocal local;
    late ReceiptRepositoryImpl repo;
    setUp(() {
      local = FakeLocal();
      repo = ReceiptRepositoryImpl(local);
    });

    test(
      'add stores a new expense with a fresh id, then reads it back',
      () async {
        expect(
          (await repo.addReceipt(item(id: 42, isIncome: true))).isSuccess,
          isTrue,
        );
        final all = (await repo.getAllReceipts()).getOrNull()!;
        expect(all.single.id, 1);
        expect(all.single.isIncome, isFalse);
        expect((await repo.getReceiptById(1)).getOrNull()?.title, 'Keells');
        expect(await repo.getReceiptById(99), const Success<ResepItem?>(null));
      },
    );

    test('update and delete', () async {
      local.rows[5] = ReceiptMapper.toModel(item(id: 5));
      await repo.updateReceipt(
        ResepItem(
          id: 5,
          title: 'Edited',
          price: 1,
          category: AppCategories.otherExpense,
          dateTime: DateTime(2026),
        ),
      );
      expect(local.rows[5]!.title, 'Edited');
      await repo.deleteReceipt(5);
      expect(local.rows, isEmpty);
    });

    test('data-source exceptions become failures, never throws', () async {
      local.error = const CacheException('disk');
      expect(
        (await repo.getAllReceipts()).failureOrNull(),
        isA<DatabaseFailure>(),
      );
      expect(
        (await repo.addReceipt(item())).failureOrNull(),
        isA<DatabaseFailure>(),
      );
      expect(
        (await repo.getReceiptById(1)).failureOrNull(),
        isA<DatabaseFailure>(),
      );
      expect(
        (await repo.updateReceipt(item(id: 1))).failureOrNull(),
        isA<DatabaseFailure>(),
      );
      expect(
        (await repo.deleteReceipt(1)).failureOrNull(),
        isA<DatabaseFailure>(),
      );
      local.error = StateError('odd');
      expect(
        (await repo.getAllReceipts()).failureOrNull(),
        isA<UnknownFailure>(),
      );
    });
  });

  group('ReceiptAiRepositoryImpl', () {
    test('returns the parsed receipt', () async {
      final repo = ReceiptAiRepositoryImpl(FakeRemote(), FakeConnectivity());
      expect((await repo.scanImage('/a.jpg')).getOrNull()?.id, 1);
      expect((await repo.parseText('x')).getOrNull()?.id, 2);
    });

    test('maps timeouts, AI and parse errors to failures', () async {
      final remote = FakeRemote();
      final repo = ReceiptAiRepositoryImpl(remote, FakeConnectivity());
      remote.error = const AppTimeoutException('slow');
      expect(
        (await repo.scanImage('/a.jpg')).failureOrNull(),
        isA<TimeoutFailure>(),
      );
      remote.error = const AiServiceException('no key');
      expect((await repo.parseText('x')).failureOrNull(), isA<AiFailure>());
      remote.error = const ParseException('bad');
      expect((await repo.parseText('x')).failureOrNull(), isA<ParseFailure>());
    });
  });

  test('offline: AI calls fail fast with NetworkFailure', () async {
    final remote = FakeRemote();
    final repo = ReceiptAiRepositoryImpl(
      remote,
      FakeConnectivity()..online = false,
    );
    final failure = (await repo.scanImage('/a.jpg')).failureOrNull();
    expect(failure, isA<NetworkFailure>());
    expect(failure!.userMessage, contains('No internet connection'));
    expect((await repo.parseText('x')).failureOrNull(), isA<NetworkFailure>());
  });

  group('ReceiptImageRepositoryImpl + ImagePickerDataSource', () {
    test('returns the picked path, or null when cancelled', () async {
      final picker = FakeImagePicker()..path = '/tmp/r.jpg';
      final repo = ReceiptImageRepositoryImpl(ImagePickerDataSource(picker));
      expect(
        await repo.pickImage(ReceiptImageSource.camera),
        const Success<String?>('/tmp/r.jpg'),
      );
      expect(picker.lastSource, ImageSource.camera);
      picker.path = null;
      expect(
        await repo.pickImage(ReceiptImageSource.gallery),
        const Success<String?>(null),
      );
      expect(picker.lastSource, ImageSource.gallery);
    });

    test(
      'a denied camera or photo permission becomes PermissionFailure',
      () async {
        for (final code in ImagePickerDataSource.deniedCodes) {
          final picker = FakeImagePicker()
            ..error = PlatformException(code: code);
          final repo = ReceiptImageRepositoryImpl(
            ImagePickerDataSource(picker),
          );
          expect(
            (await repo.pickImage(ReceiptImageSource.camera)).failureOrNull(),
            isA<PermissionFailure>(),
            reason: code,
          );
        }
      },
    );

    test('other platform errors become UnknownFailure', () async {
      final picker = FakeImagePicker()
        ..error = PlatformException(code: 'other');
      final repo = ReceiptImageRepositoryImpl(ImagePickerDataSource(picker));
      expect(
        (await repo.pickImage(ReceiptImageSource.camera)).failureOrNull(),
        isA<UnknownFailure>(),
      );
    });
  });

  test('SettingsRepositoryImpl returns the default settings', () async {
    final repo = SettingsRepositoryImpl(const DefaultSettingsLocalDataSource());
    expect(await repo.getSettings(), const Success(UserSettings.defaults));
  });
}
