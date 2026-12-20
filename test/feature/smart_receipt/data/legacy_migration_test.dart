import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:smart_receipt/core/di/modules/smart_receipt_module.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/migration_state_store.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_firestore_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/legacy_migration_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/legacy_migration_status.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/run_legacy_migration.dart';

import '../../../helpers/auth_data_fakes.dart';
import '../../../helpers/cloud_fakes.dart';

void main() {
  late FakeLocalReceipts local;
  late FakeReceiptCloud cloud;
  late FakeUserProfileDataSource profiles;
  late FakeMigrationStore store;
  late FakeSession session;
  late List<String> logged;

  LegacyMigrationRepositoryImpl repository() => LegacyMigrationRepositoryImpl(
    local: local,
    cloud: cloud,
    profiles: profiles,
    store: store,
    session: session,
  );

  Future<List<LegacyMigrationStatus>> run() =>
      RunLegacyMigration(repository())().toList();

  setUp(() {
    logged = [];
    local = FakeLocalReceipts([for (var i = 1; i <= 3; i++) legacyRow(i)]);
    cloud = FakeReceiptCloud();
    profiles = FakeUserProfileDataSource(logged);
    profiles.profiles['ann'] = const UserProfile(displayName: 'Ann', email: '');
    store = FakeMigrationStore();
    session = FakeSession(ann);
  });

  test(
    'uploads every local receipt with deterministic ids, then cleans up',
    () async {
      final statuses = await run();
      expect(statuses, const [
        MigrationInProgress(uploaded: 0, total: 3),
        MigrationInProgress(uploaded: 3, total: 3),
        MigrationCompleted(3),
      ]);
      expect(cloud.docsOf('ann').keys, [
        'legacy-dev1-1',
        'legacy-dev1-2',
        'legacy-dev1-3',
      ]);
      final doc = cloud.docsOf('ann')['legacy-dev1-1']!;
      expect(doc[ReceiptFirestoreMapper.category], 'Dining & Food');
      expect(store.ownerUid, 'ann');
      expect(store.completed, isTrue);
      expect(local.rows, isEmpty, reason: 'deleted after the confirmed upload');
      expect(profiles.profiles['ann']?.legacyMigrated, isTrue);
    },
  );

  test('batches of at most 400, with progress after each', () async {
    local = FakeLocalReceipts([for (var i = 1; i <= 850; i++) legacyRow(i)]);
    final statuses = await run();
    expect(cloud.batchSizes, [400, 400, 50]);
    expect(statuses.whereType<MigrationInProgress>().map((s) => s.uploaded), [
      0,
      400,
      800,
      850,
    ]);
    expect(statuses.last, const MigrationCompleted(850));
    expect(cloud.docsOf('ann'), hasLength(850));
  });

  test('a failed batch keeps local data; retry is idempotent', () async {
    local = FakeLocalReceipts([for (var i = 1; i <= 850; i++) legacyRow(i)]);
    cloud.failBatchAt = 1;
    final first = await run();
    expect(first.last, isA<MigrationFailed>());
    expect((first.last as MigrationFailed).failure, isA<UnknownFailure>());
    expect(local.rows, hasLength(850), reason: 'kept until confirmed');
    expect(store.completed, isFalse);
    expect(cloud.docsOf('ann'), hasLength(400));
    final firstDoc = Map.of(cloud.docsOf('ann')['legacy-dev1-1']!);

    final retry = await run();
    expect(retry.last, const MigrationCompleted(850));
    expect(cloud.docsOf('ann'), hasLength(850), reason: 'no duplicates');
    expect(
      cloud.docsOf('ann')['legacy-dev1-1']?['createdAt'],
      firstDoc['createdAt'],
    );
    expect(local.rows, isEmpty);
  });

  test('offline: fails with NetworkFailure and keeps everything', () async {
    cloud.errors['batch'] = const NetworkException('offline');
    cloud.failBatchAt = 0;
    final statuses = await run();
    expect((statuses.last as MigrationFailed).failure, isA<NetworkFailure>());
    expect(local.rows, hasLength(3));
  });

  test('never runs again once completed', () async {
    store.completed = true;
    expect(await run(), const [MigrationNotNeeded()]);
    expect(cloud.batchSizes, isEmpty);
  });

  test('never runs for a second account on the same device', () async {
    store.ownerUid = 'ann';
    session.currentUser = bob;
    expect(await run(), const [MigrationNotNeeded()]);
    expect(cloud.docsOf('bob'), isEmpty);
    expect(local.rows, hasLength(3), reason: 'still belongs to ann');
  });

  test('the first account can resume after signing back in', () async {
    store.ownerUid = 'ann';
    expect((await run()).last, const MigrationCompleted(3));
  });

  test(
    'no local data: marks the device as migrated and does nothing',
    () async {
      local = FakeLocalReceipts([]);
      expect(await run(), const [MigrationNotNeeded()]);
      expect(store.completed, isTrue);
      expect(store.ownerUid, 'ann');
    },
  );

  test('legacy "Other" and icon-only rows upload as canonical names', () async {
    local = FakeLocalReceipts([
      legacyRow(1, category: 'Other'),
      legacyRow(2, category: 'Fuel', iconCodePoint: 0xe000),
    ]);
    await run();
    final docs = cloud.docsOf('ann');
    expect(docs['legacy-dev1-1']?['category'], 'Other Expense');
    expect(docs['legacy-dev1-2']?['category'], 'Transportation & Fuel');
  });

  test(
    'a failed profile flag or local cleanup does not fail the upload',
    () async {
      profiles.errors['markLegacyMigrated'] = StateError('rules');
      final statuses = await run();
      expect(statuses.last, const MigrationCompleted(3));
    },
  );

  test('signed out or unreadable local data fails safely', () async {
    session.currentUser = null;
    expect(
      ((await run()).single as MigrationFailed).failure,
      isA<AuthFailure>(),
    );
    session.currentUser = ann;
    local.error = const CacheException('corrupt');
    expect(
      ((await run()).single as MigrationFailed).failure,
      isA<DatabaseFailure>(),
    );
  });

  test('status values', () {
    expect(const MigrationInProgress(uploaded: 1, total: 4).fraction, 0.25);
    expect(const MigrationInProgress(uploaded: 0, total: 0).fraction, 1);
  });

  group('account deletion clears local legacy receipts', () {
    late GetIt sl;
    setUp(() {
      sl = GetIt.asNewInstance();
      sl.registerSingleton<MigrationStateStore>(store);
      sl.registerSingleton<ReceiptLocalDataSource>(local);
    });

    test('only when they belong to the deleted account', () async {
      store.ownerUid = 'ann';
      for (final step in localUserStateSteps(sl)) {
        await step('bob');
      }
      expect(local.rows, hasLength(3));
      for (final step in localUserStateSteps(sl)) {
        await step('ann');
      }
      expect(local.rows, isEmpty);
      expect(store.ownerUid, 'ann', reason: 'device flag is kept');
    });
  });
}
