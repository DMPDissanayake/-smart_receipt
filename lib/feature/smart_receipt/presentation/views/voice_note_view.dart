import 'dart:async';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';
import 'package:smart_receipt/utils/app_animations.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceNoteView extends StatefulWidget {
  const VoiceNoteView({super.key});

  @override
  State<VoiceNoteView> createState() => _VoiceNoteViewState();
}

class _VoiceNoteViewState extends State<VoiceNoteView> {
  final SpeechToText _speechToText = SpeechToText();
  final ReceiptScannerService _scannerService = sl<ReceiptScannerService>();

  bool _speechEnabled = false;
  bool _isListening = false;
  bool _isLoading = false;
  String _lastWords = '';
  String _currentLocaleId = '';
  Timer? _timer;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _speechToText.cancel();
    super.dispose();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize(
      onStatus: (status) {
        // Speech recognition එක auto stop වුණොත් Timer සහ State එක update කිරීම
        if (status == 'done' || status == 'notListening') {
          if (mounted && _isListening) {
            setState(() => _isListening = false);
            _timer?.cancel();
          }
        }
      },
      onError: (errorNotification) {
        if (mounted && _isListening) {
          setState(() => _isListening = false);
          _timer?.cancel();
        }
      },
    );

    if (_speechEnabled) {
      // Device එකේ System Locale එක ලබාගැනීම (Sinhala / English ඕනෑම එකකට සපෝට් කිරීමට)
      var systemLocale = await _speechToText.systemLocale();
      _currentLocaleId = systemLocale?.localeId ?? '';
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _resetState() {
    setState(() {
      _lastWords = '';
      _duration = Duration.zero;
    });
  }

  void _startListening() async {
    setState(() {
      _lastWords = '';
      _isListening = true;
    });

    _startTimer();

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(
        seconds: 60,
      ), // උපරිම තප්පර 60ක් දක්වා Record වේ
      pauseFor: const Duration(
        seconds: 5,
      ), // කතා කිරීම නැවැත්තුවොත් තප්පර 5ක් Pause එකක් දේ
      partialResults: true, // කතා කරන අතරතුර වචන Screen එකේ පෙන්වයි
      cancelOnError: false, // පොඩි error එකකදී එකපාරටම stop නොවීමට
      listenMode: ListenMode
          .dictation, // Long continuous sentences & mixed language සපෝට් කිරීමට
      localeId: _currentLocaleId.isNotEmpty ? _currentLocaleId : null,
    );
  }

  void _startTimer() {
    _duration = Duration.zero;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _duration += const Duration(seconds: 1));
      }
    });
  }

  void _stopListening() async {
    await _speechToText.stop();
    _timer?.cancel();
    if (mounted) {
      setState(() {
        _isListening = false;
      });
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (mounted) {
      setState(() {
        _lastWords = result.recognizedWords;
      });
    }
  }

  Future<void> _processVoiceNote() async {
    if (_lastWords.isEmpty) {
      _resetState();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newItem = await _scannerService.processReceiptText(_lastWords);
      if (mounted) {
        _showResultBottomSheet(newItem);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.initColors().errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showResultBottomSheet(ResepItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptResultBottomSheet(
        item: item,
        onConfirm: (updatedItem) {
          _resetState();
        },
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RcepitAppBar(isGoBackEnabled: true, title: 'Voice Note'),
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: Padding(
          // FAB එක උඩින් Text නොවෙන ලෙස bottom padding එකක් යොදා ඇත
          padding: EdgeInsets.only(bottom: 100.h),
          child: _isLoading
              ? _buildLoadingState()
              : _isListening
              ? _buildListeningState()
              : _buildIdleOrRecordedState(),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: AvatarGlow(
        animate: _isListening,
        glowColor: AppColors.initColors().primaryColor,
        duration: const Duration(milliseconds: 2000),
        glowShape: BoxShape.circle,
        repeat: true,
        child: FloatingActionButton(
          onPressed: () {
            if (!_speechEnabled) return;

            if (_isListening) {
              _stopListening();
              return;
            }

            if (_lastWords.isNotEmpty) {
              _processVoiceNote();
            } else {
              _startListening();
            }
          },
          backgroundColor: AppColors.initColors().primaryColor,
          shape: const CircleBorder(),
          child: Icon(
            _isListening
                ? Icons.stop_rounded
                : (_lastWords.isNotEmpty ? Icons.check : Icons.mic),
            color: AppColors.initColors().nonChangeWhite,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(AppAnimations.repoat, width: 120.w, height: 120.h),
          SizedBox(height: 16.h),
          Text(
            "Analyzing Voice Note with AI...",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: AppDimensions.kFontSize12,
              color: AppColors.initColors().blackTextColor.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListeningState() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(AppAnimations.voice, width: 180.w, height: 180.h),
            SizedBox(height: 16.h),
            Text(
              _formatDuration(_duration),
              style: TextStyle(
                fontSize: AppDimensions.kFontSize24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.initColors().primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: AppColors.initColors().primaryColor.withOpacity(0.15),
                ),
              ),
              child: Text(
                _lastWords.isNotEmpty
                    ? _lastWords
                    : 'Listening... Speak now...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppDimensions.kFontSize16,
                  color: AppColors.initColors().blackTextColor.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdleOrRecordedState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: _lastWords.isNotEmpty
                    ? AppColors.initColors().primaryColor.withOpacity(0.05)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16.r),
                border: _lastWords.isNotEmpty
                    ? Border.all(
                        color: AppColors.initColors().primaryColor.withOpacity(
                          0.2,
                        ),
                      )
                    : null,
              ),
              child: Text(
                _lastWords.isNotEmpty
                    ? _lastWords
                    : 'Press the button and start speaking...\n\ne.g., "I spent 5000 rupees on groceries at Keells yesterday"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppDimensions.kFontSize16,
                  height: 1.4,
                  color: _lastWords.isNotEmpty
                      ? AppColors.initColors().blackTextColor
                      : AppColors.initColors().blackTextColor.withOpacity(0.5),
                ),
              ),
            ),
            if (_lastWords.isNotEmpty) ...[
              SizedBox(height: 20.h),
              TextButton.icon(
                onPressed: _startListening,
                icon: Icon(
                  Icons.replay,
                  color: AppColors.initColors().primaryColor,
                ),
                label: Text(
                  'Re-record',
                  style: TextStyle(
                    color: AppColors.initColors().primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
