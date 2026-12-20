import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final Color? confirmButtonColor;
  final Color? confirmTextColor;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.content,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    required this.onConfirm,
    required this.onCancel,
    this.confirmButtonColor,
    this.confirmTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: _contentBox(context),
    );
  }

  Widget _contentBox(BuildContext context) {
    final colors = AppColors.initColors();
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: colors.nonChangeWhite,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontSize: AppDimensions.kFontSize18,
              fontWeight: FontWeight.w500,
              color: colors.blackTextColor,
            ),
          ),
          SizedBox(height: 15.h),
          Text(
            content,
            style: TextStyle(
              fontSize: AppDimensions.kFontSize12,
              fontWeight: FontWeight.w400,
              color: colors.blackTextColor.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.left,
          ),
          SizedBox(height: 22.h),
          Row(
            children: [
              Expanded(
                child: AppButtonOutline(
                  buttonText: cancelText,
                  hasBorder: true,
                  onTapButton: onCancel,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppButton(
                  buttonText: confirmText,
                  buttonColor: confirmButtonColor ?? colors.errorColor,
                  textColor: confirmTextColor ?? colors.nonChangeWhite,
                  onTapButton: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
