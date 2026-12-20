import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';

/// User preferences such as the monthly budget.
abstract interface class SettingsRepository {
  Future<Result<UserSettings>> getSettings();
}
