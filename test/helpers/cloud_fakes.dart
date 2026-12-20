import 'dart:async';

import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/migration_state_store.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/firestore_receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/models/resep_item_model.dart';

class FakeSession implements SessionProvider {
  @override
  SessionUser? currentUser;
  FakeSession([this.currentUser]);
}

const ann = SessionUser(uid: 'ann', displayName: 'Ann', email: 'ann@x.co');
const bob = SessionUser(uid: 'bob', displayName: 'Bob', email: 'bob@x.co');

/// In-memory Firestore receipts, per uid. Errors can be scripted per call
/// name; [failBatchAt] makes the n-th batch (0-based) fail once.
class FakeReceiptCloud implements ReceiptCloudDataSource {
  final Map<String, Map<String, Map<String, dynamic>>> users = {};
  final Map<String, StreamController<List<ReceiptDocument>>> _watchers = {};
  final Map<String, Object> errors = {};
  final List<int> batchSizes = [];
  final List<String> writes = [];
  int? failBatchAt;
  int _batches = 0;
  int _ids = 0;

  Map<String, Map<String, dynamic>> docsOf(String uid) =>
      users.putIfAbsent(uid, () => {});

  void _check(String name) {
    final error = errors[name];
    if (error != null) throw error;
  }

  List<ReceiptDocument> _list(String uid) => [
    for (final entry in docsOf(uid).entries)
      ReceiptDocument(entry.key, entry.value),
  ];

  void _notify(String uid) => _watchers[uid]?.add(_list(uid));

  @override
  Stream<List<ReceiptDocument>> watchAll(String uid) {
    _check('watchAll');
    final controller = _watchers.putIfAbsent(
      uid,
      () => StreamController.broadcast(),
    );
    return Stream.multi((sink) {
      sink.add(_list(uid));
      final sub = controller.stream.listen(sink.add, onError: sink.addError);
      sink.onCancel = sub.cancel;
    });
  }

  void failWatch(String uid, Object error) => _watchers[uid]?.addError(error);

  @override
  Future<List<ReceiptDocument>> getAll(String uid) async {
    _check('getAll');
    return _list(uid);
  }

  @override
  Future<ReceiptDocument?> getById(String uid, String id) async {
    _check('getById');
    final data = docsOf(uid)[id];
    return data == null ? null : ReceiptDocument(id, data);
  }

  @override
  String newId(String uid) => 'auto-${_ids++}';

  @override
  Future<void> write(
    String uid,
    String id,
    Map<String, dynamic> data, {
    required bool merge,
  }) async {
    _check('write');
    writes.add('${merge ? 'merge' : 'set'}:$uid/$id');
    docsOf(uid)[id] = merge ? {...?docsOf(uid)[id], ...data} : data;
    _notify(uid);
  }

  @override
  Future<void> delete(String uid, String id) async {
    _check('delete');
    docsOf(uid).remove(id);
    _notify(uid);
  }

  @override
  Future<void> writeBatchConfirmed(
    String uid,
    List<ReceiptDocument> docs,
  ) async {
    final index = _batches++;
    if (failBatchAt == index) {
      failBatchAt = null;
      _check('batch');
      throw StateError('batch $index failed');
    }
    batchSizes.add(docs.length);
    for (final doc in docs) {
      docsOf(uid)[doc.id] = doc.data;
    }
  }
}

class FakeMigrationStore implements MigrationStateStore {
  String? ownerUid;
  bool completed;
  String? storedInstallId;

  FakeMigrationStore({this.ownerUid, this.completed = false});

  @override
  Future<MigrationState> read() async => MigrationState(
    ownerUid: ownerUid,
    completed: completed,
    installId: storedInstallId,
  );

  @override
  Future<void> claim(String ownerUid) async => this.ownerUid = ownerUid;

  @override
  Future<String> installId() async => storedInstallId ??= 'dev1';

  @override
  Future<void> markCompleted() async => completed = true;
}

class FakeLocalReceipts implements ReceiptLocalDataSource {
  final List<ResepItemModel> rows;
  Object? error;
  int deleteAllCalls = 0;

  FakeLocalReceipts(this.rows);

  @override
  Future<List<ResepItemModel>> getAll() async {
    if (error case final e?) throw e;
    return List.of(rows);
  }

  @override
  Future<void> deleteAll() async {
    deleteAllCalls++;
    rows.clear();
  }
}

/// A legacy Isar row, optionally with the old "Other" placeholder category
/// or an icon code point instead of a known name.
ResepItemModel legacyRow(
  int id, {
  String category = 'Dining & Food',
  int? iconCodePoint,
  double price = 10,
}) => ResepItemModel()
  ..id = id
  ..title = 'Legacy $id'
  ..price = price
  ..dateTime = DateTime(2025, 6, id % 28 + 1)
  ..isIncome = false
  ..category = (CategoryModel()
    ..name = category
    ..iconCodePoint = iconCodePoint
    ..colorValue = 0xFF000000);
