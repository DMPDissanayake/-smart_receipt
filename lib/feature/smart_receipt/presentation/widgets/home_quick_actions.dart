import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/queck_action_button.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

/// The four home shortcuts: scan, add manually, voice note, expenses.
class HomeQuickActions extends StatelessWidget {
  final VoidCallback onAddManually;

  const HomeQuickActions({super.key, required this.onAddManually});

  @override
  Widget build(BuildContext context) {
    Widget row(Widget left, Widget right) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(child: left),
          SizedBox(width: 24.w),
          Expanded(child: right),
        ],
      ),
    );

    return Column(
      children: [
        row(
          QueckActionButton(
            icon: AppImages.svgScan,
            title: 'Scan Receipt',
            onTap: () => Navigator.pushNamed(context, Routes.kScanReceiptView),
          ),
          QueckActionButton(
            icon: AppImages.svgManual,
            title: 'Add Manually',
            onTap: onAddManually,
          ),
        ),
        SizedBox(height: 16.h),
        row(
          QueckActionButton(
            icon: AppImages.svgVoice,
            title: 'Voice Note',
            onTap: () => Navigator.pushNamed(context, Routes.kVoiceNoteView),
          ),
          QueckActionButton(
            icon: AppImages.cvgExpences,
            title: 'Expenses',
            onTap: () => Navigator.pushNamed(context, Routes.kItemsView),
          ),
        ),
      ],
    );
  }
}
