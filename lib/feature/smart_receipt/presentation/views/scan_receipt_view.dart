import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/shared/widgets/app_button.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';
import 'package:smart_receipt/utils/app_animations.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';
import 'package:smart_receipt/utils/app_images.dart';
import 'package:svg_flutter/svg_flutter.dart';

class ScanReceiptView extends StatefulWidget {
  const ScanReceiptView({super.key});

  @override
  State<ScanReceiptView> createState() => _ScanReceiptViewState();
}

class _ScanReceiptViewState extends State<ScanReceiptView> {
  final ReceiptScannerService _scannerService = sl<ReceiptScannerService>();
  late final ReceiptBloc _bloc;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ReceiptBloc>(context);
  }

  Future<void> _pickAndProcessImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? imageFile = await picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (imageFile == null || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newItem = await _scannerService.processReceiptImage(imageFile.path);
      if (mounted) {
        _showResultBottomSheet(newItem);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showResultBottomSheet(ResepItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptResultBottomSheet(
        item: item,
        onConfirm: (updatedItem) {
          _bloc.add(AddReceiptEvent(updatedItem));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RcepitAppBar(isGoBackEnabled: true, title: 'Scan Receipt'),
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: BlocListener<ReceiptBloc, ReceiptState>(
        listener: (_, state) {
          if (state is ReceiptOperationState) {
            setState(() {
              if (state.isSuccess) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            });
          } else if (state is ReceiptError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure.userMessage),
                backgroundColor: AppColors.initColors().errorColor,
              ),
            );
          }
        },
        child: SafeArea(
          child: _isLoading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        AppAnimations.repoat,
                        width: 120.w,
                        height: 120.h,
                        fit: BoxFit.fill,
                        delegates: LottieDelegates(
                          values: [
                            ValueDelegate.color(const [
                              '**',
                            ], value: AppColors.initColors().primaryColor),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        "Analyzing Receipt with AI...",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: AppDimensions.kFontSize12,
                          height: AppDimensions.kLineHeight22(10),
                          letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                          color: AppColors.initColors().blackTextColor
                              .withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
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
                                letterSpacing: AppDimensions.kLetterSpacing14(
                                  1,
                                ),
                                color: AppColors.initColors().blackTextColor
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppButton(
                        buttonText: 'Scan with Camera',
                        onTapButton: () =>
                            _pickAndProcessImage(ImageSource.camera),
                        prefixIcon: Icon(
                          Icons.camera_alt_rounded,
                          color: AppColors.initColors().nonChangeWhite,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      AppButtonOutline(
                        buttonText: 'Pick from Gallery',
                        hasBorder: true,
                        onTapButton: () =>
                            _pickAndProcessImage(ImageSource.gallery),
                        prefixIcon: Icon(
                          Icons.photo_library_rounded,
                          size: 20,
                          color: AppColors.initColors().primaryColor,
                        ),
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
