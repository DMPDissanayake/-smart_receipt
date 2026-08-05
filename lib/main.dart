import 'package:flutter/material.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const SmartResept());
}
