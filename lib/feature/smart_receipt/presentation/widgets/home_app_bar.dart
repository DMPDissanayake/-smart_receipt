import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/user_avatar.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Greeting with the account avatar; tapping the avatar opens the account
/// screen.
class HomeAppBar extends StatelessWidget {
  final AppUser? user;
  final String username;
  final VoidCallback onTapProfile;

  const HomeAppBar({
    super.key,
    required this.user,
    required this.username,
    required this.onTapProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        children: [
          // Account avatar: Google photo or initials.
          Semantics(
            button: true,
            label: 'Account',
            excludeSemantics: true,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTapProfile,
              child: UserAvatar(user: user, radius: 24.r),
            ),
          ),
          SizedBox(width: 12.w),

          // Greeting & Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Good afternoon',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: AppDimensions.kFontSize12,
                    height: AppDimensions.kLineHeight22(1),
                    letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                    color: AppColors.initColors().blackTextColor.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hello, $username',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppDimensions.kFontSize14,
                          height: AppDimensions.kLineHeight22(14),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().blackTextColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    // SvgPicture.asset(
                    //   AppImages.svgHand,
                    //   color: AppColors.initColors().primaryColor,
                    //   height: 18.h,
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
