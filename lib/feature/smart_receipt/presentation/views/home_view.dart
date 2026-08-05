import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/expense_summary_card.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/resept_item_card.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/home_app_bar.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/queck_action_button.dart';
import 'package:smart_receipt/utils/app_categories.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final List<ResepItem> resepItems = [
    ResepItem(
      title: 'Monthly Salary',
      category: AppCategories.incomeCategories[0], // Salary / Wages
      price: 150000,
      dateTime: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ResepItem(
      title: 'Keels Supermarket',
      category: AppCategories.expenseCategories[0], // Groceries
      price: 7800,
      dateTime: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ResepItem(
      title: 'Uber Ride',
      category: AppCategories.expenseCategories[2], // Transportation
      price: 1200,
      dateTime: DateTime.now().subtract(const Duration(days: 4)),
    ),
    ResepItem(
      title: 'Odel Shopping',
      category: AppCategories.expenseCategories[4], // Shopping
      price: 12500,
      dateTime: DateTime.now().subtract(const Duration(days: 5)),
    ),
    ResepItem(
      title: 'Freelance Project',
      category: AppCategories.incomeCategories[1], // Business / Freelance
      price: 25000,
      dateTime: DateTime.now().subtract(const Duration(days: 6)),
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: BlocListener<SmartReseptBloc, SmartReseptState>(
          listener: (_, state) {},
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 16.h),
                HomeAppBar(
                  profileurl: null,
                  username: 'DMP Dissnayake',
                  onTapNotification: () {},
                ),
                SizedBox(height: 16.h),
                ExpenseSummaryCard(),
                SizedBox(height: 32.h),
                //Button Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: QueckActionButton(
                          icon: AppImages.svgScan,
                          title: 'Scan Receipt',
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              Routes.kScanReceiptView,
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 24.w),
                      Expanded(
                        child: QueckActionButton(
                          icon: AppImages.svgManual,
                          title: 'Add Manually',
                          onTap: () {
                            //TODO Add Manually
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: QueckActionButton(
                          icon: AppImages.svgVoice,
                          title: 'Voice Note',
                          onTap: () {
                            Navigator.pushNamed(context, Routes.kVoiceNoteView);
                          },
                        ),
                      ),
                      SizedBox(width: 24.w),
                      Expanded(
                        child: QueckActionButton(
                          icon: AppImages.cvgExpences,
                          title: 'Expenses',
                          onTap: () {
                            //TODO Expenses
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions (5)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppDimensions.kFontSize14,
                          height: AppDimensions.kLineHeight22(14),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().blackTextColor,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          //TODO See all
                        },
                        child: Row(
                          children: [
                            Text(
                              'See all',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: AppDimensions.kFontSize14,
                                height: AppDimensions.kLineHeight22(14),
                                letterSpacing: AppDimensions.kLetterSpacing14(
                                  -2.5,
                                ),
                                color: AppColors.initColors().primaryColor,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16.h,
                              color: AppColors.initColors().primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: resepItems.length > 5
                        ? 5
                        : resepItems.length, // Define your list size
                    itemBuilder: (context, index) {
                      final item = resepItems[index];
                      return ResepItemCard(resepItem: item, onTap: () {});
                    },
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
