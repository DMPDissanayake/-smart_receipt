import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/logging/crash_reporter.dart';
import 'package:smart_receipt/core/logging/global_error_handlers.dart';

/// Replace with a Crashlytics or Sentry implementation to report crashes.
const CrashReporter _crashReporter = NoopCrashReporter();

void main() {
  const logger = AppLogger(crashReporter: _crashReporter);
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    installGlobalErrorHandlers(logger);
    await DotenvEnvConfig.load(logger);
    await setupDependencies(logger: logger);
    runApp(const SmartResept());
  }, (error, stackTrace) => logZoneError(logger, error, stackTrace));
}
