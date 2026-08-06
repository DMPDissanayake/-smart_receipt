import 'package:flutter/material.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  await dotenv.load(fileName: ".env");
  runApp(const SmartResept());
}
