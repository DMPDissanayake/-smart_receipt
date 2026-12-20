import 'dart:io';
import 'dart:typed_data';

import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/ai_client.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/image_mime_type.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_parser.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_prompts.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Reads receipts with AI. Throws typed exceptions from core/error.
abstract interface class ReceiptRemoteDataSource {
  Future<ResepItem> scanImage(String imagePath);
  Future<ResepItem> parseText(String text);
}

/// Reads a file's bytes. Injected so tests don't touch the file system.
typedef ReadFileBytes = Future<Uint8List> Function(String path);

Future<Uint8List> _readFile(String path) async {
  final file = File(path);
  if (!await file.exists()) {
    throw const ParseException('Selected image file does not exist');
  }
  return file.readAsBytes();
}

class ReceiptRemoteDataSourceImpl implements ReceiptRemoteDataSource {
  /// How long one AI request may take before it fails.
  static const Duration requestTimeout = Duration(seconds: 30);

  final AiClient _client;
  final ReadFileBytes _readBytes;
  final DateTime Function() _clock;
  final Duration _timeout;

  ReceiptRemoteDataSourceImpl(
    this._client, {
    ReadFileBytes? readBytes,
    DateTime Function()? clock,
    Duration timeout = requestTimeout,
  }) : _readBytes = readBytes ?? _readFile,
       _clock = clock ?? DateTime.now,
       _timeout = timeout;

  @override
  Future<ResepItem> scanImage(String imagePath) async {
    final bytes = await _readBytes(imagePath);
    return _ask([
      AiTextPart(ReceiptPrompts.image()),
      AiDataPart(detectImageMimeType(bytes), bytes),
    ]);
  }

  @override
  Future<ResepItem> parseText(String text) => _ask([
    AiTextPart(ReceiptPrompts.voice(_clock())),
    AiTextPart('Transcribed Text: $text'),
  ]);

  Future<ResepItem> _ask(List<AiPart> parts) async {
    final text = await _client
        .generateJson(parts)
        .timeout(
          _timeout,
          onTimeout: () => throw AppTimeoutException(
            'AI request took longer than ${_timeout.inSeconds}s',
          ),
        );
    return parseReceiptJson(text, now: _clock());
  }
}
