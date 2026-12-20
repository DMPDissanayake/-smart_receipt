import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';

/// Stored receipts. Implementations throw [CacheException] on failure.
abstract interface class ReceiptLocalDataSource {
  /// All receipts, newest first.
  Future<List<ResepItemModel>> getAll();
  Future<ResepItemModel?> getById(int id);

  /// Inserts or replaces (by id) a receipt.
  Future<void> put(ResepItemModel model);
  Future<void> delete(int id);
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
      inspector: true,
    );
  }

  @override
  Future<List<ResepItemModel>> getAll() => _run(
    'read receipts',
    (isar) => isar.resepItemModels.where().sortByDateTimeDesc().findAll(),
  );

  @override
  Future<ResepItemModel?> getById(int id) =>
      _run('read receipt $id', (isar) => isar.resepItemModels.get(id));

  @override
  Future<void> put(ResepItemModel model) => _run(
    'save receipt',
    (isar) => isar.writeTxn(() => isar.resepItemModels.put(model)),
  );

  @override
  Future<void> delete(int id) => _run(
    'delete receipt $id',
    (isar) => isar.writeTxn(() => isar.resepItemModels.delete(id)),
  );

  Future<T> _run<T>(String action, Future<T> Function(Isar isar) body) async {
    try {
      return await body(await _db);
    } on IsarError catch (error) {
      throw CacheException('Could not $action', cause: error);
    }
  }
}
