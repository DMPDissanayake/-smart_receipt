import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';
import 'package:smart_receipt/utils/app_animations.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:svg_flutter/svg.dart';

class VoiceNoteView extends StatefulWidget {
  const VoiceNoteView({super.key});

  @override
  State<VoiceNoteView> createState() => _VoiceNoteViewState();
}

class _VoiceNoteViewState extends State<VoiceNoteView> {
  final ReceiptScannerService _scannerService = sl<ReceiptScannerService>();
  late final ReceiptBloc _bloc;

  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<ReceiptBloc>();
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Speech recognition is not available. Check microphone and speech permissions.',
          ),
          backgroundColor: AppColors.initColors().errorColor,
        ),
      );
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
    await _processVoiceNote();
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
  }

  Future<void> _processVoiceNote() async {
    if (_lastWords.isEmpty || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Assuming processReceiptText exists and works similarly to processReceiptImage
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
        setState(() {
          _isLoading = false;
          _lastWords = '';
        });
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
          _bloc.add(AddReceiptEvent(updatedItem));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RcepitAppBar(isGoBackEnabled: true, title: 'Voice Note'),
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: BlocListener<ReceiptBloc, ReceiptState>(
          listener: (_, state) {
            if (state is ReceiptOperationState && state.isSuccess) {
              // Pop the bottom sheet
              Navigator.pop(context);
              // Pop the VoiceNoteView to go back
              Navigator.pop(context);
            } else if (state is ReceiptError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.failure.userMessage),
                  backgroundColor: AppColors.initColors().errorColor,
                ),
              );
            }
          },
          child: Builder(
            builder: (context) {
              if (_isLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        AppAnimations.repoat, // Reusing the analyzing animation
                        width: 120.w,
                        height: 120.h,
                        fit: BoxFit.fill,
                        delegates: LottieDelegates(
                          values: [
                            ValueDelegate.color(const [
                              '**',
                            ], value: AppColors.initColors().primaryColor),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        "Analyzing Voice Note with AI...",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: AppDimensions.kFontSize12,
                          height: AppDimensions.kLineHeight22(10),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().blackTextColor
                              .withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (_speechToText.isListening || _lastWords.isNotEmpty) {
                return Column(
                  children: [
                    SizedBox(height: 48.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Lottie.asset(
                          AppAnimations.voice,
                          width: 250.w,
                          height: 250.w,
                          fit: BoxFit.fill,
                          delegates: LottieDelegates(
                            values: [
                              ValueDelegate.color(const [
                                '**',
                              ], value: AppColors.initColors().primaryColor),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 48.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.initColors().primaryColor.withValues(
                            alpha: 0.2,
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            width: 1,
                            color: AppColors.initColors().primaryColor,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 20.h,
                          ),
                          child: Text(
                            _lastWords.isEmpty ? 'Listening...' : _lastWords,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: AppDimensions.kFontSize14,
                              height: AppDimensions.kLineHeight22(22),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().blackTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    AppImages.svgVoice,
                    colorFilter: ColorFilter.mode(
                      AppColors.initColors().primaryColor,
                      BlendMode.srcIn,
                    ),
                    width: 120.w,
                    height: 120.h,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Tap the microphone to start recording your expense.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: AppDimensions.kFontSize14,
                      color: AppColors.initColors().blackTextColor.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: InkWell(
        onTap: () {
          if (_speechToText.isNotListening) {
            _startListening();
          } else {
            _stopListening();
          }
        },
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
