import 'package:smart_receipt/feature/smart_receipt/domain/entities/legacy_migration_status.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/legacy_migration_repository.dart';

/// Uploads this device's pre-account receipts to the signed-in account, the
/// first time an account signs in on this device. Safe to run again.
class RunLegacyMigration {
  final LegacyMigrationRepository _repository;
  const RunLegacyMigration(this._repository);

  Stream<LegacyMigrationStatus> call() => _repository.run();
}
