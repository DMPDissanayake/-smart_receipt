import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_receipt/core/error/exceptions.dart';

/// What this device remembers about the legacy migration.
class MigrationState {
  /// The first account that signed in on this device; the only one the
  /// local receipts are uploaded to.
  final String? ownerUid;
  final bool completed;

  /// Random per-install id, part of the migrated document ids so two
  /// devices never overwrite each other's receipts.
  final String? installId;

  const MigrationState({this.ownerUid, this.completed = false, this.installId});
}

/// Device-level storage for [MigrationState]. Not cleared on sign-out or
/// account deletion, so the migration never runs for a second account.
abstract interface class MigrationStateStore {
  Future<MigrationState> read();
  Future<void> claim(String ownerUid);
  Future<String> installId();
  Future<void> markCompleted();
}

class SharedPreferencesMigrationStateStore implements MigrationStateStore {
  static const String ownerKey = 'legacy_migration.owner_uid';
  static const String completedKey = 'legacy_migration.completed';
  static const String installIdKey = 'legacy_migration.install_id';

  final SharedPreferencesAsync _prefs;
  final Random _random;

  SharedPreferencesMigrationStateStore([
    SharedPreferencesAsync? prefs,
    Random? random,
  ]) : _prefs = prefs ?? SharedPreferencesAsync(),
       _random = random ?? Random.secure();

  Future<T> _run<T>(String action, Future<T> Function() body) async {
    try {
      return await body();
    } on Exception catch (error) {
      throw CacheException('Could not $action', cause: error);
    }
  }

  @override
  Future<MigrationState> read() => _run(
    'read migration state',
    () async => MigrationState(
      ownerUid: await _prefs.getString(ownerKey),
      completed: await _prefs.getBool(completedKey) ?? false,
      installId: await _prefs.getString(installIdKey),
    ),
  );

  @override
  Future<void> claim(String ownerUid) =>
      _run('save migration owner', () => _prefs.setString(ownerKey, ownerUid));

  @override
  Future<String> installId() => _run('save install id', () async {
    final existing = await _prefs.getString(installIdKey);
    if (existing != null) return existing;
    final id = List.generate(
      12,
      (_) => _random.nextInt(36).toRadixString(36),
    ).join();
    await _prefs.setString(installIdKey, id);
    return id;
  });

  @override
  Future<void> markCompleted() =>
      _run('save migration state', () => _prefs.setBool(completedKey, true));
}
