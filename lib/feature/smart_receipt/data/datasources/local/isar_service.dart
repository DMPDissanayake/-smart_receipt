import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';

class IsarService {
  late Future<Isar> db;

  IsarService() {
    db = openDB();
  }

  Future<Isar> openDB() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      return await Isar.open(
        [ResepItemModelSchema],
        directory: dir.path,
        inspector: true,
      );
    }
    return Future.value(Isar.getInstance());
  }

  // 2. Add
  Future<void> saveTransaction(ResepItemModel transaction) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.resepItemModels.put(transaction);
    });
  }

  // 3. Get All Items
  Future<List<ResepItemModel>> getAllTransactions() async {
    final isar = await db;
    return await isar.resepItemModels.where().sortByDateTimeDesc().findAll();
  }

  // 4. Get Single Item
  Future<ResepItemModel?> getTransactionById(int id) async {
    final isar = await db;
    return await isar.resepItemModels.get(id);
  }

  // 5. Delete Item
  Future<void> deleteTransaction(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.resepItemModels.delete(id);
    });
  }

  Future<void> updateTransaction(ResepItemModel transaction) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.resepItemModels.put(transaction);
    });
  }

  // 6. Live Stream
  Stream<List<ResepItemModel>> listenToTransactions() async* {
    final isar = await db;
    yield* isar.resepItemModels.where().sortByDateTimeDesc().watch(
      fireImmediately: true,
    );
  }
}
