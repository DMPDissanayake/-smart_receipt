import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/utils/app_constants.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

class SmartResept extends StatelessWidget {
  const SmartResept({super.key});

  /// App-wide messenger, so errors from the shared ReceiptBloc are shown
  /// once, whichever screen is on top.
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ReceiptBloc>(create: (context) => sl<ReceiptBloc>()),
      ],
      child: BlocListener<ReceiptBloc, ReceiptState>(
        listenWhen: (_, state) =>
            state is ReceiptOperationState && !state.isSuccess,
        listener: (_, state) {
          final failure = (state as ReceiptOperationState).failure;
          final messenger = messengerKey.currentState;
          if (failure != null && messenger != null) {
            showFailureSnackBar(messenger, failure);
          }
        },
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: messengerKey,
              title: AppConstants.appName,
              initialRoute: Routes.kHomeView,
              onGenerateRoute: Routes.generateRoute,
              theme: ThemeData(
                fontFamily: 'Poppins',
                primaryColor: AppColors.initColors().primaryColor,
                scaffoldBackgroundColor: AppColors.initColors().nonChangeWhite,
              ),
            );
          },
        ),
      ),
    );
  }
}
