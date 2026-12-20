import 'dart:typed_data';

/// One piece of an AI request.
sealed class AiPart {
  const AiPart();
}

final class AiTextPart extends AiPart {
  final String text;
  const AiTextPart(this.text);
}

final class AiDataPart extends AiPart {
  final String mimeType;
  final Uint8List bytes;
  const AiDataPart(this.mimeType, this.bytes);
}

/// Sends a request to an AI model and returns its JSON reply as text.
///
/// The only type that knows which AI provider is used. Replace the
/// implementation (for example with a backend proxy or Firebase AI Logic)
/// without touching any other layer.
abstract interface class AiClient {
  /// Returns the model's raw JSON text, or null when it returned nothing.
  Future<String?> generateJson(List<AiPart> parts);
}
