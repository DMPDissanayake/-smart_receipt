import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';

/// Shared layout for the auth screens: logo, title, subtitle, then the form,
/// scrollable so the keyboard never hides a field.
class AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBack;

  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.initColors();
    return Scaffold(
      backgroundColor: colors.nonChangeWhite,
      appBar: showBack
          ? AppBar(
              backgroundColor: colors.nonChangeWhite,
              elevation: 0,
              foregroundColor: colors.blackTextColor,
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    AppImages.appLogo,
                    height: 72.h,
                    semanticLabel: 'Smart Receipt',
                  ),
                ),
                SizedBox(height: 24.h),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppDimensions.kFontSize22,
                      fontWeight: FontWeight.w600,
                      color: colors.blackTextColor,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppDimensions.kFontSize14,
                    color: colors.blackTextColor.withValues(alpha: 0.6),
                  ),
                ),
                SizedBox(height: 28.h),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A plain text link button in the app's primary colour.
class AuthLinkButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const AuthLinkButton({super.key, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppDimensions.kFontSize14,
        fontWeight: FontWeight.w600,
        color: AppColors.initColors().primaryColor,
      ),
    ),
  );
}
