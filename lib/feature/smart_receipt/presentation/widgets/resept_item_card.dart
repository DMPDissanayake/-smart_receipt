import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/category_style.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:intl/intl.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

class ResepItemCard extends StatelessWidget {
  final ResepItem resepItem;
  final VoidCallback? onTap;

  const ResepItemCard({super.key, required this.resepItem, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Helper to truncate the category name if it's too long
    String getShortCategoryName(String name) {
      const maxLength = 12;
      if (name.length > maxLength) {
        return '${name.substring(0, maxLength)}...';
      }
      return name;
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 80.h,
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: AppColors.initColors().nonChangeWhite,
          border: Border.all(
            width: 1,
            color: AppColors.initColors().nonChangeBlack.withValues(alpha: 0.2),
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: resepItem.category.color.withValues(alpha: 0.3),
                ),
                child: Center(
                  child: Icon(
                    resepItem.category.icon,
                    color: resepItem.category.color,
                    size: 24.h, // Adjust icon size as needed
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              // Takes the space left by the icon and the price, so long
              // merchant names are cut with an ellipsis instead of
              // overflowing the row.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      resepItem.title,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppDimensions.kFontSize12,
                        height: AppDimensions.kLineHeight22(12),
                        letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                        color: AppColors.initColors().blackTextColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: resepItem.category.color.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 8.h,
                            ),
                            child: Text(
                              getShortCategoryName(resepItem.category.name),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: AppDimensions.kFontSize10,
                                height: AppDimensions.kLineHeight22(10),
                                letterSpacing: AppDimensions.kLetterSpacing14(
                                  -2.5,
                                ),
                                color: resepItem.category.color,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            DateFormat('E, d MMM').format(resepItem.dateTime),
                            maxLines: 1,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: AppDimensions.kFontSize12,
                              height: AppDimensions.kLineHeight22(12),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().blackTextColor
                                  .withValues(alpha: 0.4),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'LKR ${resepItem.price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.kFontSize14,
                  height: AppDimensions.kLineHeight22(14),
                  letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                  color: resepItem.category.color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
