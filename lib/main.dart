import 'package:flutter/material.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DotenvEnvConfig.load();
  await setupDependencies();
  runApp(const SmartResept());
}
