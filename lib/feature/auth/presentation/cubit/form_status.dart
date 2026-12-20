import 'package:smart_receipt/core/error/failures.dart';

enum FormStatus { idle, submitting, success, failure }

/// Form fields that can show their own validation message.
enum AuthField { displayName, email, password, confirmPassword }

/// The confirm-password field must match; checked in the form, not the
/// domain, because only the form has two password fields.
const passwordsDoNotMatch = ValidationFailure(
  code: 'passwords_do_not_match',
  userMessage: 'Passwords do not match.',
);

/// The field a validation failure belongs to, from its code prefix.
AuthField? fieldOf(Failure? failure) => switch (failure) {
  ValidationFailure(:final code) when code.startsWith('display_name') =>
    AuthField.displayName,
  ValidationFailure(:final code) when code.startsWith('email') =>
    AuthField.email,
  ValidationFailure(:final code) when code == passwordsDoNotMatch.code =>
    AuthField.confirmPassword,
  ValidationFailure(:final code) when code.startsWith('password') =>
    AuthField.password,
  _ => null,
};

/// The message to show under [field], if the failure is about it.
String? fieldError(Failure? failure, AuthField field) =>
    fieldOf(failure) == field ? failure!.userMessage : null;

/// True for failures shown as a snackbar rather than under a field. A
/// cancelled Google sign-in is never shown.
bool isFormLevel(Failure? failure) =>
    failure != null &&
    fieldOf(failure) == null &&
    !(failure is AuthFailure &&
        failure.reason == AuthFailureReason.googleSignInCancelled);
