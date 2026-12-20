import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/ai_analyzing_indicator.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:svg_flutter/svg_flutter.dart';

class ScanReceiptView extends StatelessWidget {
  const ScanReceiptView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReceiptCaptureBloc>(
      create: (_) => sl<ReceiptCaptureBloc>(),
      child: const _ScanReceiptBody(),
    );
  }
}

class _ScanReceiptBody extends StatelessWidget {
  const _ScanReceiptBody();

  void _showResultBottomSheet(BuildContext context, ResepItem item) {
    final receiptBloc = context.read<ReceiptBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReceiptResultBottomSheet(
        item: item,
        onConfirm: (updatedItem) =>
            receiptBloc.add(AddReceiptEvent(updatedItem)),
      ),
    );
  }

  void _showFailure(BuildContext context, CaptureFailed state) {
    final bloc = context.read<ReceiptCaptureBloc>();
    showFailureSnackBar(
      ScaffoldMessenger.of(context),
      state.failure,
      onRetry: () => bloc.add(state.retry),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RcepitAppBar(isGoBackEnabled: true, title: 'Scan Receipt'),
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: MultiBlocListener(
        listeners: [
          BlocListener<ReceiptBloc, ReceiptState>(
            listener: (context, state) {
              if (state is ReceiptOperationState && state.isSuccess) {
                // Saved: close any open sheet and this screen, back to home.
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
          BlocListener<ReceiptCaptureBloc, ReceiptCaptureState>(
            listener: (context, state) {
              if (state is CaptureSucceeded) {
                _showResultBottomSheet(context, state.item);
              } else if (state is CaptureFailed) {
                _showFailure(context, state);
              }
            },
          ),
        ],
        child: SafeArea(
          child: BlocBuilder<ReceiptCaptureBloc, ReceiptCaptureState>(
            builder: (context, state) => state is CaptureInProgress
                ? const AiAnalyzingIndicator(
                    label: 'Analyzing Receipt with AI...',
                  )
                : const _ScanOptions(),
          ),
        ),
      ),
    );
  }
}

class _ScanOptions extends StatelessWidget {
  const _ScanOptions();

  @override
  Widget build(BuildContext context) {
    void pick(ReceiptImageSource source) =>
        context.read<ReceiptCaptureBloc>().add(CaptureImageRequested(source));

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppImages.svgScan,
                  width: 230.w,
                  height: 170.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.initColors().primaryColor,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'Point your camera at a receipt or upload one from your gallery.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: AppDimensions.kFontSize14,
                    height: AppDimensions.kLineHeight22(22),
                    letterSpacing: AppDimensions.kLetterSpacing14(1),
                    color: AppColors.initColors().blackTextColor.withValues(
                      alpha: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppButton(
            buttonText: 'Scan with Camera',
            onTapButton: () => pick(ReceiptImageSource.camera),
            prefixIcon: Icon(
              Icons.camera_alt_rounded,
              color: AppColors.initColors().nonChangeWhite,
            ),
          ),
          SizedBox(height: 16.h),
          AppButtonOutline(
            buttonText: 'Pick from Gallery',
            hasBorder: true,
            onTapButton: () => pick(ReceiptImageSource.gallery),
            prefixIcon: Icon(
              Icons.photo_library_rounded,
              size: 20,
              color: AppColors.initColors().primaryColor,
            ),
          ),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }
}
