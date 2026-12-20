import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/settings_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl
    with RepositoryGuard
    implements SettingsRepository {
  final SettingsLocalDataSource _local;
  @override
  final AppLogger logger;

  SettingsRepositoryImpl(this._local, {this.logger = const AppLogger()});

  @override
  Future<Result<UserSettings>> getSettings() => guard(_local.readSettings);
}
