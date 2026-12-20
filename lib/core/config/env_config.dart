import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';

/// Build-time configuration. Read through this interface so the source
/// (a bundled .env today, a backend later) can change in one place.
abstract interface class EnvConfig {
  /// The Gemini API key, or null when it is not configured.
  String? get geminiApiKey;
}

/// Reads values from the bundled `.env` file.
///
/// The key is still shipped inside the app: see docs/ARCHITECTURE.md.
class DotenvEnvConfig implements EnvConfig {
  const DotenvEnvConfig();

  /// Loads `.env`. Call once at startup, before reading any value.
  ///
  /// A missing or unreadable file is logged, not fatal: the app still starts
  /// and AI features report that the service is not configured.
  static Future<void> load(AppLogger logger) async {
    try {
      await dotenv.load(fileName: '.env');
    } on Object catch (error, stackTrace) {
      logger.warning(
        'Could not load .env; AI features are disabled',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  String? get geminiApiKey {
    if (!dotenv.isInitialized) return null;
    final key = dotenv.maybeGet('GEMINI_API_KEY');
    return key == null || key.isEmpty ? null : key;
  }
}
