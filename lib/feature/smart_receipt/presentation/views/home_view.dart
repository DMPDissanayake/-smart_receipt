import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: BlocListener<SmartReseptBloc, SmartReseptState>(
          listener: (_, state) {},
          child: Column(
            children: [
              SizedBox(height: 16.h),
              Text(
                'Home View',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppDimensions.kFontSize22,
                  height: AppDimensions.kLineHeight22(22),
                  letterSpacing: AppDimensions.kLetterSpacing14(-2.5),
                  color: AppColors.initColors().blackTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
