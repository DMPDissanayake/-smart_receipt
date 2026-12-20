import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// One icon + text row in the receipt details sheet.
class ReceiptDetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const ReceiptDetailRow({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.initColors().nonChangeWhite,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.h, color: color),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
          ),
        ],
      ),
    );
  }
}
