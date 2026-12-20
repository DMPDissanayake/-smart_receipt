import 'package:smart_receipt/core/error/error_mapper.dart';
import 'package:smart_receipt/core/firebase/firestore_paths.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/feature/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/migration_state_store.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/firestore_receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_firestore_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/legacy_migration_status.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/legacy_migration_repository.dart';

/// Uploads Isar receipts to the first account that signs in on this device.
///
/// - Idempotent: document ids are `legacy-<installId>-<isarId>` and the data
///   (including `createdAt`) is the same on every run, so a retry rewrites
///   the same documents.
/// - Batches of at most [FirestorePaths.maxBatchWrites], each confirmed by
///   the server before the next.
/// - Local receipts are deleted only after every batch is confirmed and the
///   device is marked as migrated.
class LegacyMigrationRepositoryImpl implements LegacyMigrationRepository {
  final ReceiptLocalDataSource _local;
  final ReceiptCloudDataSource _cloud;
  final UserProfileRemoteDataSource _profiles;
  final MigrationStateStore _store;
  final SessionProvider _session;
  final AppLogger logger;

  LegacyMigrationRepositoryImpl({
    required ReceiptLocalDataSource local,
    required ReceiptCloudDataSource cloud,
    required UserProfileRemoteDataSource profiles,
    required MigrationStateStore store,
    required SessionProvider session,
    this.logger = const AppLogger(),
  }) : _local = local,
       _cloud = cloud,
       _profiles = profiles,
       _store = store,
       _session = session;

  static String documentId(String installId, int localId) =>
      'legacy-$installId-$localId';

  @override
  Stream<LegacyMigrationStatus> run() async* {
    try {
      final uid = _session.requireUser.uid;
      final state = await _store.read();
      if (state.completed ||
          (state.ownerUid != null && state.ownerUid != uid)) {
        yield const MigrationNotNeeded();
        return;
      }
      final models = await _local.getAll();
      if (models.isEmpty) {
        await _store.claim(uid);
        await _store.markCompleted();
        yield const MigrationNotNeeded();
        return;
      }
      await _store.claim(uid);
      final installId = await _store.installId();
      final docs = [
        for (final model in models)
          ReceiptDocument(
            documentId(installId, model.id),
            ReceiptFirestoreMapper.toNewDocument(
              ReceiptMapper.toEntity(model),
              created: model.dateTime,
            ),
          ),
      ];

      var uploaded = 0;
      yield MigrationInProgress(uploaded: 0, total: docs.length);
      for (final batch in chunked(docs, FirestorePaths.maxBatchWrites)) {
        await _cloud.writeBatchConfirmed(uid, batch);
        uploaded += batch.length;
        yield MigrationInProgress(uploaded: uploaded, total: docs.length);
      }

      await _store.markCompleted();
      await _bestEffort('mark profile migrated', () async {
        await _profiles.markLegacyMigrated(uid);
      });
      await _bestEffort('delete local receipts', _local.deleteAll);
      logger.info('Legacy migration uploaded ${docs.length} receipts');
      yield MigrationCompleted(docs.length);
    } on Object catch (error, stackTrace) {
      final failure = mapErrorToFailure(error, stackTrace);
      logger.warning(
        'Legacy migration failed: ${failure.code}: ${failure.technicalMessage}',
        stackTrace: stackTrace,
      );
      yield MigrationFailed(failure);
    }
  }

  Future<void> _bestEffort(String step, Future<void> Function() body) async {
    try {
      await body();
    } on Object catch (error, stackTrace) {
      logger.warning('$step failed: $error', stackTrace: stackTrace);
    }
  }
}
