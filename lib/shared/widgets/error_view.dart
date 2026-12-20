import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/shared/error/failure_presentation.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Full-area error with an icon, title, safe message and one action:
/// Retry (when [onRetry] is given) or "Open settings" for permissions.
class ErrorView extends StatelessWidget {
  final Failure failure;
  final VoidCallback? onRetry;
  final Future<void> Function() openSettings;

  const ErrorView({
    super.key,
    required this.failure,
    this.onRetry,
    this.openSettings = openSystemAppSettings,
  });

  @override
  Widget build(BuildContext context) {
    final view = presentFailure(failure);
    final colors = AppColors.initColors();
    final VoidCallback? onAction = switch (view.action) {
      FailureAction.retry => onRetry,
      FailureAction.openSettings => () => openSettings(),
      FailureAction.none => null,
    };
    final label = failureActionLabel(view.action);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(view.icon, size: 48.h, color: colors.errorColor),
          SizedBox(height: 12.h),
          Text(
            view.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: AppDimensions.kFontSize16,
              color: colors.blackTextColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            view.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppDimensions.kFontSize14,
              color: colors.blackTextColor.withValues(alpha: 0.6),
            ),
          ),
          if (onAction != null && label != null) ...[
            SizedBox(height: 16.h),
            AppButton(buttonText: label, onTapButton: onAction),
          ],
        ],
      ),
    );
  }
}
