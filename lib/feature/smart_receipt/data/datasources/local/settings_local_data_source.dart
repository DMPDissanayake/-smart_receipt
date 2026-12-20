import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';

/// Where user settings are stored.
abstract interface class SettingsLocalDataSource {
  Future<UserSettings> readSettings();
}

/// Returns the built-in defaults. Swap for a persistent store (for example
/// shared_preferences or Isar) once settings can be edited in the app.
class DefaultSettingsLocalDataSource implements SettingsLocalDataSource {
  const DefaultSettingsLocalDataSource();

  @override
  Future<UserSettings> readSettings() async => UserSettings.defaults;
}
