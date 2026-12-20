import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:svg_flutter/svg.dart';

class ExpenseSummaryCard extends StatelessWidget {
  final ExpenseSummary expenseSummary;

  const ExpenseSummaryCard({super.key, required this.expenseSummary});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,##0", "en_US");
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E2942), Color(0xFF131B2E), Color(0xFF0A0F1D)],
            stops: [0.0, 0.6, 1.0],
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
              // Header Portion
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total spent · ${expenseSummary.currentMonthName}',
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
                        'LKR ${formatter.format(expenseSummary.totalSpentThisMonth)}',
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
                      color: AppColors.initColors().nonChangeWhite.withValues(
                        alpha: 0.1,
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
                            colorFilter: ColorFilter.mode(
                              AppColors.initColors().greenColor,
                              BlendMode.srcIn,
                            ),
                            height: 20.h,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${expenseSummary.comparisonPercentage.abs().toStringAsFixed(1)}% vs Last Mo',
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
                    '${expenseSummary.percentageUsed.toStringAsFixed(0)}% of budget used',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimensions.kFontSize13,
                      height: AppDimensions.kLineHeight22(18),
                      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                      color: AppColors.initColors().nonChangeWhite.withValues(
                        alpha: 0.8,
                      ),
                    ),
                  ),
                  Text(
                    'Limit LKR ${formatter.format(expenseSummary.budgetLimit)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: AppDimensions.kFontSize13,
                      height: AppDimensions.kLineHeight22(18),
                      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                      color: AppColors.initColors().nonChangeWhite.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              LinearProgressIndicator(
                value: (expenseSummary.percentageUsed / 100).clamp(0.0, 1.0),
                minHeight: 10.h,
                borderRadius: BorderRadius.circular(12.r),
                backgroundColor: AppColors.initColors().nonChangeWhite
                    .withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.initColors().greenColor,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.initColors().nonChangeWhite.withValues(
                    alpha: 0.07,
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
                            'Total this month',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: AppDimensions.kFontSize12,
                              height: AppDimensions.kLineHeight22(12),
                              letterSpacing: AppDimensions.kLetterSpacing14(
                                -2.5,
                              ),
                              color: AppColors.initColors().nonChangeWhite
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'LKR ${formatter.format(expenseSummary.totalSpentThisMonth)}',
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
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'LKR ${formatter.format(expenseSummary.remainingThisMonth)}',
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
