import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_details_bottom_sheet.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/expense_summary_card.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/resept_item_card.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/home_app_bar.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/queck_action_button.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final ReceiptBloc _bloc;

  List<ResepItem>? resepItems = [];
  ExpenseSummary? expenseSummary;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ReceiptBloc>(context);
    _bloc.add(LoadReceiptsEvent());
    _bloc.add(LoadHomeSummaryEvent());
  }

  void _showDetailsBottomSheet(ResepItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptDetailsBottomSheet(item: item),
    );
  }

  void _showAddManuallyBottomSheet() {
    final defaultItem = ResepItem(
      title: '',
      price: 0.0,
      category: Category(
        description: '',
        name: 'Other',
        icon: Icons.receipt_long,
        color: Colors.grey,
      ),
      dateTime: DateTime.now(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptResultBottomSheet(
        item: defaultItem,
        onConfirm: (newItem) {
          _bloc.add(AddReceiptEvent(newItem));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: BlocListener<ReceiptBloc, ReceiptState>(
          listener: (_, state) {
            if (state is ReceiptLoading) {
              if (resepItems == null || resepItems!.isEmpty) {
                setState(() {
                  isLoading = true;
                });
              }
            } else if (state is ReceiptLoaded) {
              setState(() {
                resepItems = state.receipts;
                isLoading = false;
              });
              _bloc.add(LoadHomeSummaryEvent());
            } else if (state is HomeSummaryLoaded) {
              setState(() {
                expenseSummary = state.summary;
                isLoading = false;
              });
            } else if (state is ReceiptOperationState && state.isSuccess) {
              _bloc.add(LoadReceiptsEvent());
            }
          },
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
                isLoading
                    ? Center(child: CircularProgressIndicator())
                    : ExpenseSummaryCard(expenseSummary: expenseSummary!),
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
                          onTap: _showAddManuallyBottomSheet,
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
                            Navigator.pushNamed(context, Routes.kItemsView);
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
                        'Recent Transactions (${resepItems!.length})',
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
                          Navigator.pushNamed(context, Routes.kItemsView);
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
                if (isLoading)
                  Center(
                    child: CircularProgressIndicator(
                      color: AppColors.initColors().primaryColor,
                    ),
                  ),
                resepItems!.isEmpty
                    ? Center(child: Text('No recent transactions'))
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: resepItems!.length > 5
                              ? 5
                              : resepItems!.length, // Define your list size
                          itemBuilder: (context, index) {
                            final item =
                                resepItems![index]; // Ensure item is not null
                            return ResepItemCard(
                              resepItem: item,
                              onTap: () => _showDetailsBottomSheet(item),
                            );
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
