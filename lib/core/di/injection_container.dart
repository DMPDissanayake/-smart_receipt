import 'package:get_it/get_it.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/di/modules/auth_module.dart';
import 'package:smart_receipt/core/di/modules/smart_receipt_module.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/logging/crash_reporter.dart';

/// The app's service locator.
final sl = GetIt.instance;

/// Registers every dependency. Call after the environment is loaded.
Future<void> setupDependencies({required AppLogger logger}) async {
  // Core
  sl.registerSingleton<CrashReporter>(logger.crashReporter);
  sl.registerSingleton<AppLogger>(logger);
  sl.registerLazySingleton<EnvConfig>(DotenvEnvConfig.new);

  // Features
  registerAuthModule(sl);
  registerSmartReceiptModule(sl);
}
