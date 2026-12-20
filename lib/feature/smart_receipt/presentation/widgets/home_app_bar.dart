import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:svg_flutter/svg.dart';

class HomeAppBar extends StatelessWidget {
  final String? profileurl;
  final String username;
  final VoidCallback onTapNotification;

  const HomeAppBar({
    super.key,
    required this.profileurl,
    required this.username,
    required this.onTapNotification,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        children: [
          // Profile Image
          SizedBox(
            width: 48.w,
            height: 48.h,
            child: CircleAvatar(
              radius: 24.r,
              backgroundColor: AppColors.initColors().greyColor01,
              backgroundImage: profileurl != null
                  ? NetworkImage(profileurl!)
                  : Image.asset(
                      AppImages.pngProfileImage,
                      fit: BoxFit.contain,
                    ).image,
              child: null,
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

          // Notification Button with Green Badge
          InkWell(
            onTap: onTapNotification,
            child: Container(
              padding: EdgeInsets.all(10.h),
              decoration: BoxDecoration(
                color: AppColors.initColors().primaryColor.withValues(
                  alpha: 0.25,
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.initColors().primaryColor.withValues(
                    alpha: 0.1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.initColors().primaryColor.withValues(
                      alpha: 0.05,
                    ),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppImages.svgNotification,
                  colorFilter: ColorFilter.mode(
                    AppColors.initColors().primaryColor,
                    BlendMode.srcIn,
                  ),
                  height: 20.h,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
