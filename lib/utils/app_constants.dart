import 'package:smart_receipt/core/config/env.dart';

const kOTPResendingDuration = 2;

class AppConstants {
  static final String appName = 'Smart Recept';
  static String get kGeminiApiKey => Env.geminiApiKey;
}
