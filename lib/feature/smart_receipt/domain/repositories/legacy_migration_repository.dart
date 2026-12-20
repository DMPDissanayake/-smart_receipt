import 'package:smart_receipt/feature/smart_receipt/domain/entities/legacy_migration_status.dart';

/// Uploads receipts saved on this device before accounts existed.
abstract interface class LegacyMigrationRepository {
  /// Runs (or resumes) the upload for the signed-in user and reports
  /// progress. Never errors: a failure is a [MigrationFailed] status, and
  /// the stream ends after [MigrationNotNeeded], [MigrationCompleted] or
  /// [MigrationFailed].
  Stream<LegacyMigrationStatus> run();
}
