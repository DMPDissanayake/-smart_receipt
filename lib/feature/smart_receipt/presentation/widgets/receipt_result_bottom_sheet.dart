import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/category_style.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:intl/intl.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/shared/widgets/app_text_field.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

class ReceiptResultBottomSheet extends StatefulWidget {
  final ResepItem item;
  final Function(ResepItem) onConfirm;

  const ReceiptResultBottomSheet({
    super.key,
    required this.item,
    required this.onConfirm,
  });

  @override
  State<ReceiptResultBottomSheet> createState() =>
      _ReceiptResultBottomSheetState();
}

class _ReceiptResultBottomSheetState extends State<ReceiptResultBottomSheet> {
  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late Category _selectedCategory;
  late bool _isEditing;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title);
    _priceController = TextEditingController(
      text: widget.item.price.toStringAsFixed(2),
    );
    _selectedCategory = widget.item.category;
    // If the title is empty, assume it's a new manual entry and start in editing mode.
    _isEditing = widget.item.title.isEmpty;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReceiptResultBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item != oldWidget.item) {
      _titleController.text = widget.item.title;
      _priceController.text = widget.item.price.toStringAsFixed(2);
      _selectedCategory = widget.item.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.initColors().nonChangeWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: AppColors.initColors().greyColor01,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),

          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.initColors().errorColor.withValues(
                      alpha: 0.3,
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(1.h),
                    child: Icon(
                      Icons.close,
                      color: AppColors.initColors().errorColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Header Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isEditing && widget.item.title.isEmpty
                    ? "Add New Expense"
                    : "ML OCR Detection",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppDimensions.kFontSize16,
                  height: AppDimensions.kLineHeight22(16),
                  letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                  color: AppColors.initColors().blackTextColor,
                ),
              ),
              if (widget.item.title.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.initColors().greenColor.withValues(
                      alpha: 0.4,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14.sp,
                        color: AppColors.initColors().greenColor,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "CONFIRMED",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppDimensions.kFontSize12,
                          height: AppDimensions.kLineHeight22(12),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().greenColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 20.h),

          // Title
          _buildDetailTile(
            iconColor: widget.item.category.color,
            icon: Icons.storefront_rounded,
            label: "MERCHANT",
            child: _isEditing
                ? SizedBox(
                    width: 150.w,
                    child: AppTextField(
                      controller: _titleController,
                      hideTitle: true,
                      textAlign: TextAlign.end,
                      inputTextColor: AppColors.initColors().blackTextColor,
                      // Ensure it's enabled for typing
                    ),
                  )
                : Text(
                    _titleController.text,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimensions.kFontSize14,
                      height: AppDimensions.kLineHeight22(14),
                      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                      color: AppColors.initColors().blackTextColor,
                    ),
                  ),
          ),
          SizedBox(height: 10.h),

          // Price Field
          _buildDetailTile(
            iconColor: widget.item.category.color,
            icon: Icons.attach_money,
            label: "TOTAL PRICE",
            child: _isEditing
                ? SizedBox(
                    width: 100.w,
                    child: AppTextField(
                      controller: _priceController,
                      hideTitle: true,
                      isCurrency: true,
                      textAlign: TextAlign.end,
                      // Ensure it's enabled for typing
                      inputTextColor: AppColors.initColors().blackTextColor,
                    ),
                  )
                : Text(
                    "LKR ${_priceController.text}",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimensions.kFontSize14,
                      height: AppDimensions.kLineHeight22(14),
                      letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                      color: AppColors.initColors().blackTextColor,
                    ),
                  ),
          ),
          SizedBox(height: 10.h),

          // Category Display
          _buildDetailTile(
            icon: _selectedCategory.icon,
            iconColor: _selectedCategory.color,
            label: "CATEGORY",
            child: Text(
              _selectedCategory.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.kFontSize14,
                height: AppDimensions.kLineHeight22(14),
                letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                color: AppColors.initColors().blackTextColor,
              ),
            ),
          ),
          SizedBox(height: 10.h),

          // Date Display
          _buildDetailTile(
            iconColor: widget
                .item
                .category
                .color, // This is already correct, but good to confirm
            icon: Icons.calendar_today_rounded,
            label: "DATE",
            child: Text(
              DateFormat('E, d MMM').format(widget.item.dateTime),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.kFontSize14,
                height: AppDimensions.kLineHeight22(14),
                letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                color: AppColors.initColors().blackTextColor,
              ),
            ),
          ),
          SizedBox(height: 24.h),

          // Bottom Action Buttons
          Row(
            children: [
              Expanded(
                child: AppButtonOutline(
                  buttonText: _isEditing ? "Cancel" : "Edit",
                  hasBorder: true,
                  onTapButton: () {
                    if (_isEditing) {
                      if (widget.item.title.isEmpty) {
                        Navigator.pop(
                          context,
                        ); // It's a new item, so cancel means closing.
                      } else {
                        // Revert changes and exit editing mode for an existing item.
                        setState(() {
                          _isEditing = false;
                          _titleController.text = widget.item.title;
                          _priceController.text = widget.item.price
                              .toStringAsFixed(2);
                          _selectedCategory = widget.item.category;
                        });
                      }
                    } else {
                      setState(() {
                        _isEditing = true;
                      });
                    }
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppButton(
                  buttonText: "Confirm & Save",
                  textColor: AppColors.initColors().nonChangeWhite,
                  onTapButton: () {
                    final updatedItem = ResepItem(
                      id: widget.item.id,
                      title: _titleController.text,
                      price:
                          double.tryParse(
                            _priceController.text.replaceAll(',', ''),
                          ) ??
                          widget.item.price,
                      category: _selectedCategory,
                      dateTime: widget.item.dateTime,
                    );
                    widget.onConfirm(updatedItem);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    Color? iconColor,
    required String label,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.initColors().greyColor01.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20.h,
            color:
                iconColor ??
                AppColors.initColors().nonChangeBlack.withValues(alpha: 0.4),
          ),
          SizedBox(width: 12.w),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.kFontSize12,
              height: AppDimensions.kLineHeight22(12),
              letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
              color: AppColors.initColors().nonChangeBlack.withValues(
                alpha: 0.4,
              ),
            ),
          ),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}
