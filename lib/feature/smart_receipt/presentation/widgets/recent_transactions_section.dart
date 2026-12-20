import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/resept_item_card.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

/// "Recent Transactions (n)" header with a "See all" link and the five
/// newest receipts.
class RecentTransactionsSection extends StatelessWidget {
  static const int maxItems = 5;

  final List<ResepItem> items;
  final bool isLoading;
  final ValueChanged<ResepItem> onTapItem;

  const RecentTransactionsSection({
    super.key,
    required this.items,
    required this.isLoading,
    required this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.initColors();
    TextStyle headerStyle(FontWeight weight, Color color) => TextStyle(
      fontWeight: weight,
      fontSize: AppDimensions.kFontSize14,
      height: AppDimensions.kLineHeight22(14),
      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
      color: color,
    );

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions (${items.length})',
                style: headerStyle(FontWeight.bold, colors.blackTextColor),
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(context, Routes.kItemsView),
                child: Row(
                  children: [
                    Text(
                      'See all',
                      style: headerStyle(FontWeight.w500, colors.primaryColor),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16.h,
                      color: colors.primaryColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        if (isLoading)
          Center(child: CircularProgressIndicator(color: colors.primaryColor)),
        items.isEmpty
            ? const Center(child: Text('No recent transactions'))
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length > maxItems ? maxItems : items.length,
                  itemBuilder: (context, index) => ResepItemCard(
                    resepItem: items[index],
                    onTap: () => onTapItem(items[index]),
                  ),
                ),
              ),
      ],
    );
  }
}
