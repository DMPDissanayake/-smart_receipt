import 'package:smart_receipt/core/error/failures.dart';

/// Input rules for the auth forms. Each check returns null when the value is
/// valid, or a [ValidationFailure] whose code names the field and the rule.
abstract final class AuthValidators {
  static const int passwordMinLength = 8;
  static const int displayNameMinLength = 2;
  static const int displayNameMaxLength = 50;

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _digit = RegExp(r'[0-9]');

  static const emailRequired = ValidationFailure(
    code: 'email_required',
    userMessage: 'Enter your email address.',
  );
  static const emailInvalid = ValidationFailure(
    code: 'email_invalid',
    userMessage: 'Enter a valid email address.',
  );
  static const passwordRequired = ValidationFailure(
    code: 'password_required',
    userMessage: 'Enter your password.',
  );
  static const passwordTooShort = ValidationFailure(
    code: 'password_too_short',
    userMessage: 'Use at least $passwordMinLength characters.',
  );
  static const passwordMissingLetter = ValidationFailure(
    code: 'password_missing_letter',
    userMessage: 'Include at least one letter.',
  );
  static const passwordMissingNumber = ValidationFailure(
    code: 'password_missing_number',
    userMessage: 'Include at least one number.',
  );
  static const displayNameTooShort = ValidationFailure(
    code: 'display_name_too_short',
    userMessage: 'Enter at least $displayNameMinLength characters.',
  );
  static const displayNameTooLong = ValidationFailure(
    code: 'display_name_too_long',
    userMessage: 'Use $displayNameMaxLength characters or fewer.',
  );

  static ValidationFailure? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return emailRequired;
    if (!_email.hasMatch(email)) return emailInvalid;
    return null;
  }

  /// The rules for a new password.
  static ValidationFailure? newPassword(String value) {
    if (value.isEmpty) return passwordRequired;
    if (value.length < passwordMinLength) return passwordTooShort;
    if (!_letter.hasMatch(value)) return passwordMissingLetter;
    if (!_digit.hasMatch(value)) return passwordMissingNumber;
    return null;
  }

  /// Signing in only needs a password: accounts may predate the rules.
  static ValidationFailure? existingPassword(String value) =>
      value.isEmpty ? passwordRequired : null;

  /// Length counts characters (runes), after trimming.
  static ValidationFailure? displayName(String value) {
    final length = value.trim().runes.length;
    if (length < displayNameMinLength) return displayNameTooShort;
    if (length > displayNameMaxLength) return displayNameTooLong;
    return null;
  }
}
