import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';

/// Receipts saved on this device by app versions without accounts. Read
/// only by the one-time legacy migration; normal reads and writes go to
/// Firestore. Implementations throw [CacheException] on failure.
abstract interface class ReceiptLocalDataSource {
  Future<List<ResepItemModel>> getAll();

  /// Removes every local receipt (after a confirmed upload).
  Future<void> deleteAll();
}

/// [ReceiptLocalDataSource] backed by Isar in the app documents folder.
class IsarReceiptLocalDataSource implements ReceiptLocalDataSource {
  final Future<Isar> _db;

  /// Opens (or reuses) the default Isar instance.
  IsarReceiptLocalDataSource() : _db = _open();

  /// Uses an Isar instance that is already open (for tests).
  IsarReceiptLocalDataSource.withDatabase(Future<Isar> db) : _db = db;

  static Future<Isar> _open() async {
    final existing = Isar.getInstance();
    if (existing != null) return existing;
    final dir = await getApplicationDocumentsDirectory();
    return Isar.open(
      [ResepItemModelSchema],
      directory: dir.path,
      // The inspector exposes the database over a local web socket: debug
      // builds only.
      inspector: kDebugMode,
    );
  }

  @override
  Future<List<ResepItemModel>> getAll() => _run(
    'read receipts',
    (isar) => isar.resepItemModels.where().sortByDateTimeDesc().findAll(),
  );

  @override
  Future<void> deleteAll() => _run(
    'delete local receipts',
    (isar) => isar.writeTxn(() => isar.resepItemModels.clear()),
  );

  Future<T> _run<T>(String action, Future<T> Function(Isar isar) body) async {
    try {
      return await body(await _db);
    } on IsarError catch (error) {
      throw CacheException('Could not $action', cause: error);
    }
  }
}
