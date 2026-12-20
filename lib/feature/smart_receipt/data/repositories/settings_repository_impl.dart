import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/settings_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _local;
  const SettingsRepositoryImpl(this._local);

  @override
  Future<Result<UserSettings>> getSettings() async {
    try {
      return Success(await _local.readSettings());
    } on Object catch (error) {
      return Err(DatabaseFailure(technicalMessage: '$error'));
    }
  }
}
