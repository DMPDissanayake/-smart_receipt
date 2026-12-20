import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_animations.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Animated "analyzing with AI" placeholder shown while a capture runs.
class AiAnalyzingIndicator extends StatelessWidget {
  final String label;

  const AiAnalyzingIndicator({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            AppAnimations.repoat,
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
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: AppDimensions.kFontSize12,
              height: AppDimensions.kLineHeight22(10),
              letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
              color: AppColors.initColors().blackTextColor.withValues(
                alpha: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
