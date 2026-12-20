import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/ai_client.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/gemini_ai_client.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/image_mime_type.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_prompts.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/core/config/env_config.dart';

const reply =
    '{"merchant_name": "Keells", "total_amount": 1200, '
    '"date": "2026-12-18", "category": "Groceries / Supermarket"}';

class FakeAiClient implements AiClient {
  final Future<String?> Function() respond;
  List<AiPart>? lastParts;
  FakeAiClient(this.respond);

  @override
  Future<String?> generateJson(List<AiPart> parts) {
    lastParts = parts;
    return respond();
  }
}

class NoKeyConfig implements EnvConfig {
  @override
  String? get geminiApiKey => null;
}

final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0]);
final png = Uint8List.fromList([
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
]);

Uint8List ftyp(String brand) => Uint8List.fromList([
  0,
  0,
  0,
  0x18,
  ...'ftyp'.codeUnits,
  ...brand.codeUnits,
]);

void main() {
  final today = DateTime(2026, 12, 20);

  group('detectImageMimeType', () {
    test('recognises jpeg, png, heic, heif and webp', () {
      expect(detectImageMimeType(jpeg), 'image/jpeg');
      expect(detectImageMimeType(png), 'image/png');
      expect(detectImageMimeType(ftyp('heic')), 'image/heic');
      expect(detectImageMimeType(ftyp('mif1')), 'image/heif');
      expect(
        detectImageMimeType(
          Uint8List.fromList([
            ...'RIFF'.codeUnits,
            0,
            0,
            0,
            0,
            ...'WEBP'.codeUnits,
          ]),
        ),
        'image/webp',
      );
    });

    test('defaults to jpeg for unknown or short data', () {
      expect(detectImageMimeType(Uint8List.fromList([1, 2, 3])), 'image/jpeg');
      expect(detectImageMimeType(Uint8List(0)), 'image/jpeg');
      expect(detectImageMimeType(ftyp('isom')), 'image/jpeg');
    });
  });

  group('ReceiptPrompts', () {
    test('both prompts list every expense category name exactly', () {
      for (final prompt in [
        ReceiptPrompts.image(),
        ReceiptPrompts.voice(today),
      ]) {
        for (final name in AppCategories.expenseCategoryNames) {
          expect(prompt, contains('"$name"'));
        }
      }
    });

    test('the voice prompt contains today', () {
      expect(ReceiptPrompts.voice(today), contains('2026-12-20'));
    });
  });

  test('the Gemini schema restricts category to the category names', () {
    final json = GeminiAiClient.receiptSchema().toJson();
    final category = (json['properties'] as Map)['category'] as Map;
    expect(category['enum'], AppCategories.expenseCategoryNames);
  });

  test('GeminiAiClient throws AiServiceException without an API key', () {
    expect(
      () => GeminiAiClient(NoKeyConfig()).generateJson(const [AiTextPart('x')]),
      throwsA(isA<AiServiceException>()),
    );
  });

  group('ReceiptRemoteDataSourceImpl', () {
    test(
      'scanImage sends the prompt and the image with its real MIME type',
      () async {
        final client = FakeAiClient(() async => reply);
        final source = ReceiptRemoteDataSourceImpl(
          client,
          readBytes: (_) async => png,
          clock: () => today,
        );
        final item = await source.scanImage('/tmp/receipt.png');

        expect(item.title, 'Keells');
        expect(item.category.name, 'Groceries / Supermarket');
        final data = client.lastParts!.whereType<AiDataPart>().single;
        expect(data.mimeType, 'image/png');
        expect(data.bytes, png);
      },
    );

    test('parseText sends the voice prompt and the transcript', () async {
      final client = FakeAiClient(() async => reply);
      final source = ReceiptRemoteDataSourceImpl(client, clock: () => today);
      await source.parseText('lunch 1200');
      final texts = client.lastParts!.whereType<AiTextPart>().map(
        (p) => p.text,
      );
      expect(texts.last, 'Transcribed Text: lunch 1200');
      expect(texts.first, contains('2026-12-20'));
    });

    test('throws AppTimeoutException when the AI is too slow', () async {
      final client = FakeAiClient(() => Completer<String?>().future);
      final source = ReceiptRemoteDataSourceImpl(
        client,
        timeout: const Duration(milliseconds: 10),
      );
      await expectLater(
        source.parseText('x'),
        throwsA(isA<AppTimeoutException>()),
      );
    });

    test('throws ParseException for an unreadable reply', () async {
      final source = ReceiptRemoteDataSourceImpl(
        FakeAiClient(() async => 'nope'),
      );
      await expectLater(source.parseText('x'), throwsA(isA<ParseException>()));
    });

    test('throws ParseException when the image file does not exist', () async {
      final source = ReceiptRemoteDataSourceImpl(
        FakeAiClient(() async => reply),
      );
      await expectLater(
        source.scanImage('/definitely/missing/receipt.jpg'),
        throwsA(isA<ParseException>()),
      );
    });

    test('uses a 30 second timeout by default', () {
      expect(
        ReceiptRemoteDataSourceImpl.requestTimeout,
        const Duration(seconds: 30),
      );
    });
  });
}
