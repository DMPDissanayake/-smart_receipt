import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:svg_flutter/svg.dart';

class ExpenseSummaryCard extends StatelessWidget {
  const ExpenseSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1E2942),
              const Color(0xFF131B2E),
              const Color(0xFF0A0F1D),
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
          boxShadow: const [
            BoxShadow(
              offset: Offset(4, 4),
              blurRadius: 10,
              color: Color(0x29000000),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total spent · July',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: AppDimensions.kFontSize12,
                          height: AppDimensions.kLineHeight22(12),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().nonChangeWhite,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'LKR 125,000',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppDimensions.kFontSize18,
                          height: AppDimensions.kLineHeight22(18),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().nonChangeWhite,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.initColors().nonChangeWhite.withOpacity(
                        0.1,
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            AppImages.svgRating,
                            color: AppColors.initColors().greenColor,
                            height: 20.h,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '8.2% vs June',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: AppDimensions.kFontSize12,
                              height: AppDimensions.kLineHeight22(14),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().nonChangeWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '69% of budget used',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimensions.kFontSize13,
                      height: AppDimensions.kLineHeight22(18),
                      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                      color: AppColors.initColors().nonChangeWhite.withOpacity(
                        0.8,
                      ),
                    ),
                  ),
                  Text(
                    'Limit LKR 180,000',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: AppDimensions.kFontSize13,
                      height: AppDimensions.kLineHeight22(18),
                      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                      color: AppColors.initColors().nonChangeWhite.withOpacity(
                        0.5,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              LinearProgressIndicator(
                value: 0.50,
                minHeight: 10.h,
                borderRadius: BorderRadius.circular(12.r),
                backgroundColor: AppColors.initColors().nonChangeWhite
                    .withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.initColors().greenColor,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.initColors().nonChangeWhite.withOpacity(
                    0.07,
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Remaining this month',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: AppDimensions.kFontSize12,
                              height: AppDimensions.kLineHeight22(12),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().nonChangeWhite
                                  .withOpacity(0.5),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'LKR 180,000',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: AppDimensions.kFontSize20,
                              height: AppDimensions.kLineHeight22(18),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().nonChangeWhite,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saved',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: AppDimensions.kFontSize12,
                              height: AppDimensions.kLineHeight22(12),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().nonChangeWhite
                                  .withOpacity(0.5),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'LKR 180,000',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: AppDimensions.kFontSize20,
                              height: AppDimensions.kLineHeight22(18),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().greenColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
