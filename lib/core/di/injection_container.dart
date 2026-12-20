import 'package:get_it/get_it.dart';
import 'package:smart_receipt/core/di/modules/smart_receipt_module.dart';

/// The app's service locator.
final sl = GetIt.instance;

/// Registers every dependency. Each feature has its own module.
Future<void> setupDependencies() async {
  registerSmartReceiptModule(sl);
}
