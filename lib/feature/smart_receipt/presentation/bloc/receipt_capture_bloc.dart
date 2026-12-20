import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/parse_voice_expense.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/pick_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/scan_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_state.dart';

/// Scan and voice capture: picks a photo or takes a transcript and reads it
/// with AI through use cases. One instance per capture screen.
class ReceiptCaptureBloc
    extends Bloc<ReceiptCaptureEvent, ReceiptCaptureState> {
  final PickReceiptImage _pickImage;
  final ScanReceiptImage _scanImage;
  final ParseVoiceExpense _parseVoice;

  ReceiptCaptureBloc({
    required PickReceiptImage pickImage,
    required ScanReceiptImage scanImage,
    required ParseVoiceExpense parseVoice,
  }) : _pickImage = pickImage,
       _scanImage = scanImage,
       _parseVoice = parseVoice,
       super(const CaptureIdle()) {
    on<CaptureImageRequested>(_onImageRequested);
    on<CaptureImagePathSubmitted>(
      (event, emit) => _read(emit, event, () => _scanImage(event.imagePath)),
    );
    on<CaptureVoiceSubmitted>(
      (event, emit) => _read(emit, event, () => _parseVoice(event.text)),
    );
  }

  Future<void> _onImageRequested(
    CaptureImageRequested event,
    Emitter<ReceiptCaptureState> emit,
  ) async {
    final picked = await _pickImage(event.source);
    final path = picked.fold<String?>(
      onSuccess: (path) => path,
      onFailure: (failure) {
        emit(CaptureFailed(failure, retry: event));
        return null;
      },
    );
    // A null path without a failure means the user cancelled.
    if (path == null) return;
    await _read(emit, CaptureImagePathSubmitted(path), () => _scanImage(path));
  }

  Future<void> _read(
    Emitter<ReceiptCaptureState> emit,
    ReceiptCaptureEvent request,
    Future<Result<ResepItem>> Function() read,
  ) async {
    emit(const CaptureInProgress());
    final result = await read();
    emit(
      result.fold(
        onSuccess: CaptureSucceeded.new,
        onFailure: (failure) => CaptureFailed(failure, retry: request),
      ),
    );
  }
}
