import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/utils/app_constants.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

class SmartResept extends StatelessWidget {
  const SmartResept({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppConstants.appName,
          //initialRoute: Routes.kProductView,
          onGenerateRoute: Routes.generateRoute,
          theme: ThemeData(
            fontFamily: 'Poppins',
            primaryColor: AppColors.initColors().primaryColor,
            scaffoldBackgroundColor: AppColors.initColors().nonChangeWhite,
          ),
        );
      },
    );
  }
}
