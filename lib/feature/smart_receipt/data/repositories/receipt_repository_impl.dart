import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/firestore_receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_firestore_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';

/// Receipts in Firestore under the signed-in user. The uid is read on every
/// call, so a new account never sees the previous one's data.
class ReceiptRepositoryImpl with RepositoryGuard implements ReceiptRepository {
  final ReceiptCloudDataSource _cloud;
  final SessionProvider _session;
  @override
  final AppLogger logger;

  ReceiptRepositoryImpl(
    this._cloud,
    this._session, {
    this.logger = const AppLogger(),
  });

  String get _uid => _session.requireUser.uid;

  static List<ResepItem> _entities(List<ReceiptDocument> docs) => [
    for (final doc in docs)
      ReceiptFirestoreMapper.fromDocument(doc.id, doc.data),
  ];

  @override
  Future<Result<void>> addReceipt(ResepItem receipt) => guard(() {
    final uid = _uid;
    // New entries are always expenses and get a fresh id.
    final expense = ResepItem(
      title: receipt.title,
      price: receipt.price,
      category: receipt.category,
      dateTime: receipt.dateTime,
      description: receipt.description,
      isIncome: false,
    );
    return _cloud.write(
      uid,
      _cloud.newId(uid),
      ReceiptFirestoreMapper.toNewDocument(expense),
      merge: false,
    );
  });

  @override
  Future<Result<List<ResepItem>>> getAllReceipts() =>
      guard(() async => _entities(await _cloud.getAll(_uid)));

  @override
  Stream<Result<List<ResepItem>>> watchReceipts() =>
      guardStream(() => _cloud.watchAll(_uid).map(_entities));

  @override
  Future<Result<ResepItem?>> getReceiptById(String id) => guard(() async {
    final doc = await _cloud.getById(_uid, id);
    return doc == null
        ? null
        : ReceiptFirestoreMapper.fromDocument(doc.id, doc.data);
  });

  @override
  Future<Result<void>> updateReceipt(ResepItem receipt) => guard(() {
    final id =
        receipt.id ??
        (throw const CacheException('Cannot update a receipt without an id'));
    return _cloud.write(
      _uid,
      id,
      ReceiptFirestoreMapper.toUpdate(receipt),
      merge: true,
    );
  });

  @override
  Future<Result<void>> deleteReceipt(String id) =>
      guard(() => _cloud.delete(_uid, id));
}
