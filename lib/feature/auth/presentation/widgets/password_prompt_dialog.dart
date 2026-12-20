import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/password_field.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Asks for the account password. Returns it, or null when cancelled.
Future<String?> showPasswordPrompt(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Continue',
}) => showDialog<String>(
  context: context,
  builder: (_) => _PasswordPromptDialog(
    title: title,
    message: message,
    confirmText: confirmText,
  ),
);

class _PasswordPromptDialog extends StatefulWidget {
  final String title;
  final String message;
  final String confirmText;

  const _PasswordPromptDialog({
    required this.title,
    required this.message,
    required this.confirmText,
  });

  @override
  State<_PasswordPromptDialog> createState() => _PasswordPromptDialogState();
}

class _PasswordPromptDialogState extends State<_PasswordPromptDialog> {
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }
    Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.initColors();
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      backgroundColor: colors.nonChangeWhite,
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontSize: AppDimensions.kFontSize18,
                fontWeight: FontWeight.w500,
                color: colors.blackTextColor,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              widget.message,
              style: TextStyle(
                fontSize: AppDimensions.kFontSize12,
                color: colors.blackTextColor.withValues(alpha: 0.7),
              ),
            ),
            SizedBox(height: 16.h),
            PasswordField(
              controller: _password,
              errorText: _error,
              onSubmitted: (_) => _submit(),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: AppButtonOutline(
                    buttonText: 'Cancel',
                    hasBorder: true,
                    onTapButton: () => Navigator.of(context).pop(),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppButton(
                    buttonText: widget.confirmText,
                    onTapButton: _submit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
