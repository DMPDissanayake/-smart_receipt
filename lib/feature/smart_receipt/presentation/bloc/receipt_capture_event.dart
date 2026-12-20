import 'package:equatable/equatable.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';

sealed class ReceiptCaptureEvent extends Equatable {
  const ReceiptCaptureEvent();

  @override
  List<Object?> get props => [];
}

/// Take or choose a photo, then read it with AI.
final class CaptureImageRequested extends ReceiptCaptureEvent {
  final ReceiptImageSource source;
  const CaptureImageRequested(this.source);

  @override
  List<Object?> get props => [source];
}

/// Read an already picked photo with AI (also used to retry).
final class CaptureImagePathSubmitted extends ReceiptCaptureEvent {
  final String imagePath;
  const CaptureImagePathSubmitted(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}

/// Read a spoken expense description with AI.
final class CaptureVoiceSubmitted extends ReceiptCaptureEvent {
  final String text;
  const CaptureVoiceSubmitted(this.text);

  @override
  List<Object?> get props => [text];
}
