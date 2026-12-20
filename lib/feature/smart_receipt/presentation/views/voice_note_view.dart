import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/ai_analyzing_indicator.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/voice_note_panels.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceNoteView extends StatelessWidget {
  const VoiceNoteView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReceiptCaptureBloc>(
      create: (_) => sl<ReceiptCaptureBloc>(),
      child: const _VoiceNoteBody(),
    );
  }
}

/// Shown when the microphone or speech permission is denied, or the device
/// has no speech recognizer.
const PermissionFailure speechUnavailable = PermissionFailure(
  code: 'speech_unavailable',
  userMessage:
      'Speech recognition is not available. Check microphone and speech '
      'permissions.',
);

class _VoiceNoteBody extends StatefulWidget {
  const _VoiceNoteBody();

  @override
  State<_VoiceNoteBody> createState() => _VoiceNoteBodyState();
}

class _VoiceNoteBodyState extends State<_VoiceNoteBody> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  /// This has to happen only once per app
  Future<void> _initSpeech() async {
    final enabled = await _speechToText.initialize();
    if (!mounted) return;
    setState(() => _speechEnabled = enabled);
  }

  Future<void> _startListening() async {
    if (!_speechEnabled) {
      // Permission denied or no speech recognizer on this device.
      showFailureSnackBar(ScaffoldMessenger.of(context), speechUnavailable);
      return;
    }
    await _speechToText.listen(onResult: _onSpeechResult);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _stopListening() async {
    await _speechToText.stop();
    if (!mounted) return;
    setState(() {});
    if (_lastWords.isNotEmpty) {
      context.read<ReceiptCaptureBloc>().add(CaptureVoiceSubmitted(_lastWords));
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() => _lastWords = result.recognizedWords);
  }

  void _showResultBottomSheet(ResepItem item) {
    final receiptBloc = context.read<ReceiptBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReceiptResultBottomSheet(
        item: item,
        onConfirm: (updatedItem) =>
            receiptBloc.add(AddReceiptEvent(updatedItem)),
      ),
    );
  }

  void _onCaptureState(BuildContext context, ReceiptCaptureState state) {
    if (state is CaptureSucceeded || state is CaptureFailed) {
      setState(() => _lastWords = '');
    }
    if (state is CaptureSucceeded) {
      _showResultBottomSheet(state.item);
    } else if (state is CaptureFailed) {
      final bloc = context.read<ReceiptCaptureBloc>();
      showFailureSnackBar(
        ScaffoldMessenger.of(context),
        state.failure,
        onRetry: () => bloc.add(state.retry),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RcepitAppBar(isGoBackEnabled: true, title: 'Voice Note'),
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            BlocListener<ReceiptBloc, ReceiptState>(
              listener: (context, state) {
                if (state is ReceiptOperationState && state.isSuccess) {
                  // Saved: close any open sheet and this screen, back to home.
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
            BlocListener<ReceiptCaptureBloc, ReceiptCaptureState>(
              listener: _onCaptureState,
            ),
          ],
          child: BlocBuilder<ReceiptCaptureBloc, ReceiptCaptureState>(
            builder: (context, state) {
              if (state is CaptureInProgress) {
                return const AiAnalyzingIndicator(
                  label: 'Analyzing Voice Note with AI...',
                );
              }
              if (_speechToText.isListening || _lastWords.isNotEmpty) {
                return VoiceTranscriptPanel(words: _lastWords);
              }
              return const VoiceIdlePrompt();
            },
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: InkWell(
        onTap: _speechToText.isNotListening ? _startListening : _stopListening,
        child: Container(
          width: 60.w,
          height: 60.h,
          decoration: BoxDecoration(
            color: AppColors.initColors().primaryColor,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Center(
            child: Icon(
              _speechToText.isNotListening ? Icons.mic : Icons.mic_off,
              color: AppColors.initColors().nonChangeWhite,
              size: 28.h,
            ),
          ),
        ),
      ),
    );
  }
}
