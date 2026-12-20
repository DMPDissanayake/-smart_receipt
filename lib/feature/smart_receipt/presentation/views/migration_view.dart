import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/legacy_migration_status.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/migration_cubit.dart';
import 'package:smart_receipt/shared/widgets/error_view.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Shows [child] once the one-time legacy upload is done or not needed;
/// until then, its progress (or the failure with Retry).
class MigrationGate extends StatelessWidget {
  final Widget child;
  const MigrationGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MigrationCubit, LegacyMigrationStatus?>(
        builder: (context, status) => switch (status) {
          MigrationNotNeeded() || MigrationCompleted() => child,
          _ => MigrationView(status: status),
        },
      );
}

class MigrationView extends StatelessWidget {
  final LegacyMigrationStatus? status;
  const MigrationView({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.initColors();
    final status = this.status;
    return Scaffold(
      backgroundColor: colors.nonChangeWhite,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: switch (status) {
              MigrationFailed(:final failure) => ErrorView(
                failure: failure,
                onRetry: () => context.read<MigrationCubit>().start(),
              ),
              MigrationInProgress(:final uploaded, :final total) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Moving your receipts to your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppDimensions.kFontSize18,
                        fontWeight: FontWeight.w600,
                        color: colors.blackTextColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  LinearProgressIndicator(
                    value: status.fraction,
                    color: colors.primaryColor,
                    semanticsLabel: 'Upload progress',
                    semanticsValue: '$uploaded of $total',
                  ),
                  SizedBox(height: 12.h),
                  Text('$uploaded of $total receipts uploaded'),
                  SizedBox(height: 8.h),
                  Text(
                    'Please keep the app open.',
                    style: TextStyle(
                      color: colors.blackTextColor.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              _ => const CircularProgressIndicator(
                semanticsLabel: 'Preparing your account',
              ),
            },
          ),
        ),
      ),
    );
  }
}
