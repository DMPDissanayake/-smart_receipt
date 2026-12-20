import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/ai_client.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

/// [AiClient] that calls Gemini directly with the API key from [EnvConfig].
class GeminiAiClient implements AiClient {
  static const String modelName = 'gemini-3.6-flash';

  final EnvConfig _config;
  GenerativeModel? _model;

  GeminiAiClient(this._config);

  /// JSON shape of a receipt. `category` is restricted to the built-in
  /// expense category names, so the model can only answer with one of them.
  static Schema receiptSchema() => Schema.object(
    properties: {
      'merchant_name': Schema.string(description: 'Name of the store.'),
      'total_amount': Schema.number(description: 'Total amount paid.'),
      'date': Schema.string(description: 'Date as YYYY-MM-DD, or "".'),
      'category': Schema.enumString(
        enumValues: AppCategories.expenseCategoryNames,
        description: 'Best matching expense category.',
      ),
    },
    requiredProperties: ['merchant_name', 'total_amount', 'date', 'category'],
  );

  GenerativeModel get _generativeModel {
    final existing = _model;
    if (existing != null) return existing;
    final apiKey = _config.geminiApiKey;
    if (apiKey == null) {
      throw const AiServiceException('GEMINI_API_KEY is not configured');
    }
    return _model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: receiptSchema(),
      ),
    );
  }

  @override
  Future<String?> generateJson(List<AiPart> parts) async {
    final response = await _generativeModel.generateContent([
      Content.multi([
        for (final part in parts)
          switch (part) {
            AiTextPart(:final text) => TextPart(text),
            AiDataPart(:final mimeType, :final bytes) => DataPart(
              mimeType,
              bytes,
            ),
          },
      ]),
    ]);
    return response.text;
  }
}
