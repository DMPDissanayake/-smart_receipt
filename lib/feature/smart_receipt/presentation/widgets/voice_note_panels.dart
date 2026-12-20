import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_animations.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:svg_flutter/svg.dart';

/// Voice animation plus the live transcript while the user speaks.
class VoiceTranscriptPanel extends StatelessWidget {
  final String words;

  const VoiceTranscriptPanel({super.key, required this.words});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.initColors().primaryColor;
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
                  ValueDelegate.color(const ['**'], value: primary),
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
              color: primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(width: 1, color: primary),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              child: Text(
                words.isEmpty ? 'Listening...' : words,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: AppDimensions.kFontSize14,
                  height: AppDimensions.kLineHeight22(22),
                  letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                  color: AppColors.initColors().blackTextColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shown before recording starts.
class VoiceIdlePrompt extends StatelessWidget {
  const VoiceIdlePrompt({super.key});

  @override
  Widget build(BuildContext context) {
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
            color: AppColors.initColors().blackTextColor.withValues(alpha: 0.4),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }
}
