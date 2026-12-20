import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Drag handle, close button, title and the optional "CONFIRMED" badge of
/// the receipt result sheet.
class ResultSheetHeader extends StatelessWidget {
  final String title;
  final bool showConfirmedBadge;

  const ResultSheetHeader({
    super.key,
    required this.title,
    required this.showConfirmedBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Drag Handle
        SizedBox(height: 12.h),
        Container(
          width: 40.w,
          height: 6.h,
          decoration: BoxDecoration(
            color: AppColors.initColors().greyColor01,
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),

        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.initColors().errorColor.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(1.h),
                  child: Icon(
                    Icons.close,
                    color: AppColors.initColors().errorColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        // Header Status
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: AppDimensions.kFontSize16,
                height: AppDimensions.kLineHeight22(16),
                letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                color: AppColors.initColors().blackTextColor,
              ),
            ),
            if (showConfirmedBadge)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.initColors().greenColor.withValues(
                    alpha: 0.4,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14.sp,
                      color: AppColors.initColors().greenColor,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      "CONFIRMED",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: AppDimensions.kFontSize12,
                        height: AppDimensions.kLineHeight22(12),
                        letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                        color: AppColors.initColors().greenColor,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
