import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:svg_flutter/svg.dart';

class QueckActionButton extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;
  const QueckActionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 100.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: AppColors.initColors().nonChangeWhite,
          border: Border.all(
            width: 1,
            color: AppColors.initColors().primaryColor.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.initColors().nonChangeBlack.withValues(
                alpha: 0.12,
              ),
              offset: const Offset(4, 0),
              blurRadius: 24,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              colorFilter: ColorFilter.mode(
                AppColors.initColors().primaryColor,
                BlendMode.srcIn,
              ),
              height: 25.h,
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: AppDimensions.kFontSize12,
                height: AppDimensions.kLineHeight22(12),
                letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                color: AppColors.initColors().blackTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
