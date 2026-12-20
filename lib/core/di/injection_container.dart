import 'package:get_it/get_it.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/di/modules/smart_receipt_module.dart';

/// The app's service locator.
final sl = GetIt.instance;

/// Registers every dependency. Call after the environment is loaded.
Future<void> setupDependencies() async {
  // Core
  sl.registerLazySingleton<EnvConfig>(DotenvEnvConfig.new);

  // Features
  registerSmartReceiptModule(sl);
}
