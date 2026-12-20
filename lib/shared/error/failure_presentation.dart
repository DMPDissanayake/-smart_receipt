import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:smart_receipt/core/error/failures.dart';

/// What the user can do about a failure.
enum FailureAction { retry, openSettings, none }

/// User-facing text and action for a [Failure]. Never contains exception
/// text: the message is the failure's safe [Failure.userMessage].
class FailureView {
  final String title;
  final String message;
  final FailureAction action;
  final IconData icon;

  const FailureView({
    required this.title,
    required this.message,
    required this.action,
    required this.icon,
  });
}

/// The single mapping from failures to UI text. Swap the strings for
/// localized ones here when the app adds translations.
FailureView presentFailure(Failure failure) => switch (failure) {
  NetworkFailure() => FailureView(
    title: 'No internet connection',
    message: failure.userMessage,
    action: FailureAction.retry,
    icon: Icons.wifi_off_rounded,
  ),
  TimeoutFailure() => FailureView(
    title: 'Request timed out',
    message: failure.userMessage,
    action: FailureAction.retry,
    icon: Icons.timer_off_rounded,
  ),
  AiFailure() => FailureView(
    title: 'AI service unavailable',
    message: failure.userMessage,
    action: FailureAction.retry,
    icon: Icons.cloud_off_rounded,
  ),
  ParseFailure() => FailureView(
    title: "Couldn't read the receipt",
    message: failure.userMessage,
    action: FailureAction.retry,
    icon: Icons.receipt_long_rounded,
  ),
  PermissionFailure() => FailureView(
    title: 'Permission needed',
    message: failure.userMessage,
    action: FailureAction.openSettings,
    icon: Icons.lock_outline_rounded,
  ),
  DatabaseFailure() => FailureView(
    title: 'Storage problem',
    message: failure.userMessage,
    action: FailureAction.retry,
    icon: Icons.storage_rounded,
  ),
  ValidationFailure() => FailureView(
    title: 'Check your input',
    message: failure.userMessage,
    action: FailureAction.none,
    icon: Icons.info_outline_rounded,
  ),
  AuthFailure(:final reason) => FailureView(
    title: switch (reason) {
      AuthFailureReason.emailNotVerified => 'Verify your email',
      AuthFailureReason.requiresRecentLogin => 'Confirm it is you',
      AuthFailureReason.accountDeletionIncomplete => 'Account not deleted',
      _ => 'Sign-in problem',
    },
    message: failure.userMessage,
    action: switch (reason) {
      AuthFailureReason.signInFailed ||
      AuthFailureReason.accountDeletionIncomplete => FailureAction.retry,
      _ => FailureAction.none,
    },
    icon: Icons.person_off_outlined,
  ),
  UnknownFailure() => FailureView(
    title: 'Something went wrong',
    message: failure.userMessage,
    action: FailureAction.retry,
    icon: Icons.error_outline_rounded,
  ),
};

/// Label for the button or snackbar action of [action].
String? failureActionLabel(FailureAction action) => switch (action) {
  FailureAction.retry => 'Retry',
  FailureAction.openSettings => 'Open settings',
  FailureAction.none => null,
};

/// Opens this app's page in the system settings.
Future<void> openSystemAppSettings() => AppSettings.openAppSettings();
