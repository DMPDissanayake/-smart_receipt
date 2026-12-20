import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/category_style.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_detail_row.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/shared/widgets/confirmation_dialog.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

class ReceiptDetailsBottomSheet extends StatefulWidget {
  final ResepItem item;

  const ReceiptDetailsBottomSheet({super.key, required this.item});

  @override
  State<ReceiptDetailsBottomSheet> createState() =>
      _ReceiptDetailsBottomSheetState();
}

class _ReceiptDetailsBottomSheetState extends State<ReceiptDetailsBottomSheet> {
  late final ReceiptBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ReceiptBloc>(context);
  }

  void _showEditBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptResultBottomSheet(
        item: widget.item, // Pass the current item for editing
        onConfirm: (updatedItem) {
          _bloc.add(UpdateReceiptEvent(updatedItem));
        },
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => ConfirmationDialog(
        title: 'Confirm Deletion',
        content: 'Are you sure you want to delete this receipt?',
        confirmText: 'Delete',
        onCancel: () {
          Navigator.of(dialogContext).pop();
        },
        onConfirm: () {
          if (widget.item.id != null) {
            _bloc.add(DeleteReceiptEvent(widget.item.id!));
          }
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReceiptBloc, ReceiptState>(
      bloc: _bloc,
      // Only successes are handled here: the bloc reloads receipts and the
      // summary itself, and the app root shows failures.
      listenWhen: (_, state) =>
          state is ReceiptOperationState && state.isSuccess,
      listener: (context, state) => Navigator.of(context).pop(),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.initColors().nonChangeWhite,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12.r),
            topRight: Radius.circular(12.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: AppColors.initColors().greyColor01,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Receipt Details',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppDimensions.kFontSize16,
                    height: AppDimensions.kLineHeight22(16),
                    letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                    color: AppColors.initColors().blackTextColor,
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        _showEditBottomSheet();
                      },
                      child: Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: AppColors.initColors().primaryColor.withValues(
                            alpha: 0.3,
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.edit,
                            color: AppColors.initColors().primaryColor,
                            size: 24.h,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    InkWell(
                      onTap: () {
                        _showDeleteConfirmationDialog();
                      },
                      child: Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: AppColors.initColors().errorColor.withValues(
                            alpha: 0.3,
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.delete,
                            color: AppColors.initColors().errorColor,
                            size: 24.h,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: widget.item.category.color.withValues(alpha: 0.3),
                border: Border.all(
                  color: widget.item.category.color.withValues(alpha: 0.3),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.item.category.icon,
                          size: 20.h,
                          color: widget.item.category.color,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          widget.item.category.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: AppDimensions.kFontSize14,
                            height: AppDimensions.kLineHeight22(14),
                            letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                            color: widget.item.category.color,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.w),
                    ReceiptDetailRow(
                      color: widget.item.category.color,
                      icon: Icons.storefront_rounded,
                      title: widget.item.title,
                    ),
                    SizedBox(height: 8.w),
                    ReceiptDetailRow(
                      color: widget.item.category.color,
                      icon: Icons.attach_money,
                      title: 'LKR ${widget.item.price.toStringAsFixed(2)}',
                    ),
                    SizedBox(height: 8.w),
                    ReceiptDetailRow(
                      color: widget.item.category.color,
                      icon: widget.item.category.icon,
                      title: widget.item.category.name,
                    ),
                    SizedBox(height: 8.w),
                    ReceiptDetailRow(
                      color: widget.item.category.color,
                      icon: Icons.calendar_today_rounded,
                      title: DateFormat(
                        'E, d MMM',
                      ).format(widget.item.dateTime),
                    ),
                    SizedBox(height: 16.w),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
