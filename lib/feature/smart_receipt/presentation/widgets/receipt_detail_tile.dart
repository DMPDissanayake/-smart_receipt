import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Icon, label and value row in the receipt result sheet.
class ReceiptDetailTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final Widget child;

  const ReceiptDetailTile({
    super.key,
    required this.icon,
    this.iconColor,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.initColors().greyColor01.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20.h,
            color:
                iconColor ??
                AppColors.initColors().nonChangeBlack.withValues(alpha: 0.4),
          ),
          SizedBox(width: 12.w),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.kFontSize12,
              height: AppDimensions.kLineHeight22(12),
              letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
              color: AppColors.initColors().nonChangeBlack.withValues(
                alpha: 0.4,
              ),
            ),
          ),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}
