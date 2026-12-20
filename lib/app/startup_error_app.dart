import 'package:flutter/material.dart';
import 'package:smart_receipt/utils/app_constants.dart';

/// Shown instead of the app when startup fails, for example when Firebase
/// cannot be initialized.
///
/// It depends on nothing that startup sets up (no service locator, no
/// ScreenUtil) and never shows technical details: those go to the logs.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  static const title = 'Something went wrong';
  static const message =
      "The app couldn't start. Please close it and open it again. "
      'If this keeps happening, try updating the app.';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: ThemeData(fontFamily: 'Poppins'),
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 56),
                  SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
