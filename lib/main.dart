import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/app/startup_error_app.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/firebase/firebase_startup.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/logging/crash_reporter.dart';
import 'package:smart_receipt/core/logging/global_error_handlers.dart';
import 'package:smart_receipt/firebase_options.dart';

/// Replace with a Crashlytics or Sentry implementation to report crashes.
const CrashReporter _crashReporter = NoopCrashReporter();

void main() {
  const logger = AppLogger(crashReporter: _crashReporter);
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    installGlobalErrorHandlers(logger);
    final firebaseReady = await startFirebase(
      logger,
      initialize: () => Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ),
    );
    if (!firebaseReady) {
      runApp(const StartupErrorApp());
      return;
    }
    logger.info('Firebase connected: ${Firebase.app().options.projectId}');
    // Firestore is the source of truth; its on-device cache keeps receipts
    // readable and writable offline. Must be set before first use.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );

    await DotenvEnvConfig.load(logger);
    await setupDependencies(logger: logger);
    runApp(const SmartResept());
  }, (error, stackTrace) => logZoneError(logger, error, stackTrace));
}
