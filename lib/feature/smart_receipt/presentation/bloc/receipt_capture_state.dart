import 'package:equatable/equatable.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_event.dart';

sealed class ReceiptCaptureState extends Equatable {
  const ReceiptCaptureState();

  @override
  List<Object?> get props => [];
}

final class CaptureIdle extends ReceiptCaptureState {
  const CaptureIdle();
}

/// AI is reading the photo or the voice note.
final class CaptureInProgress extends ReceiptCaptureState {
  const CaptureInProgress();
}

final class CaptureSucceeded extends ReceiptCaptureState {
  final ResepItem item;
  const CaptureSucceeded(this.item);

  @override
  List<Object?> get props => [item];
}

/// Capture failed. [retry] repeats the request that failed.
final class CaptureFailed extends ReceiptCaptureState {
  final Failure failure;
  final ReceiptCaptureEvent retry;
  const CaptureFailed(this.failure, {required this.retry});

  @override
  List<Object?> get props => [failure, retry];
}
