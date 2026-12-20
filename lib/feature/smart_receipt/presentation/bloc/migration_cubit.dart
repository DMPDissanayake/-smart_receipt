import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/legacy_migration_status.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/run_legacy_migration.dart';

/// Runs the one-time legacy upload when a user enters the app. The initial
/// state is `null` (still checking).
class MigrationCubit extends Cubit<LegacyMigrationStatus?> {
  final RunLegacyMigration _runLegacyMigration;
  StreamSubscription<LegacyMigrationStatus>? _subscription;

  MigrationCubit(this._runLegacyMigration) : super(null);

  /// Starts, or after a failure retries, the upload.
  Future<void> start() async {
    await _subscription?.cancel();
    emit(null);
    _subscription = _runLegacyMigration().listen(emit);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
