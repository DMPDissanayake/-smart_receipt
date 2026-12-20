import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';

/// The user's preferences (budget, display name).
class GetUserSettings implements UseCase<UserSettings, NoParams> {
  final SettingsRepository _repository;
  const GetUserSettings(this._repository);

  @override
  Future<Result<UserSettings>> call(NoParams params) =>
      _repository.getSettings();
}
