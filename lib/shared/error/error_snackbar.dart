import 'package:flutter/material.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/shared/error/failure_presentation.dart';

/// Shows a transient error for [failure].
///
/// Adds a Retry action when [onRetry] is given and the failure is
/// retryable, and an "Open settings" action for permission failures.
void showFailureSnackBar(
  ScaffoldMessengerState messenger,
  Failure failure, {
  VoidCallback? onRetry,
  Future<void> Function() openSettings = openSystemAppSettings,
}) {
  final view = presentFailure(failure);
  final VoidCallback? onAction = switch (view.action) {
    FailureAction.retry => onRetry,
    FailureAction.openSettings => () => openSettings(),
    FailureAction.none => null,
  };
  final label = failureActionLabel(view.action);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(view.message),
        backgroundColor: AppColors.initColors().errorColor,
        action: onAction == null || label == null
            ? null
            : SnackBarAction(
                label: label,
                textColor: AppColors.initColors().nonChangeWhite,
                onPressed: onAction,
              ),
      ),
    );
}
