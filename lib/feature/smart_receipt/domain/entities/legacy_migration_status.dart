import 'package:equatable/equatable.dart';
import 'package:smart_receipt/core/error/failures.dart';

/// Progress of the one-time upload of receipts saved on this device by app
/// versions without accounts.
sealed class LegacyMigrationStatus extends Equatable {
  const LegacyMigrationStatus();

  @override
  List<Object?> get props => [];
}

/// Nothing to upload: no local receipts, already done, or the local
/// receipts belong to the first account that signed in on this device.
final class MigrationNotNeeded extends LegacyMigrationStatus {
  const MigrationNotNeeded();
}

final class MigrationInProgress extends LegacyMigrationStatus {
  final int uploaded;
  final int total;
  const MigrationInProgress({required this.uploaded, required this.total});

  /// 0.0 to 1.0.
  double get fraction => total == 0 ? 1 : uploaded / total;

  @override
  List<Object?> get props => [uploaded, total];
}

/// Every local receipt is confirmed in the account.
final class MigrationCompleted extends LegacyMigrationStatus {
  final int total;
  const MigrationCompleted(this.total);

  @override
  List<Object?> get props => [total];
}

/// The upload stopped. Local receipts are kept; running again is safe.
final class MigrationFailed extends LegacyMigrationStatus {
  final Failure failure;
  const MigrationFailed(this.failure);

  @override
  List<Object?> get props => [failure];
}
