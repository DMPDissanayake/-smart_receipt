import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

void main() {
  group('email', () {
    test('accepts normal addresses, trimming spaces', () {
      expect(AuthValidators.email('ann@example.com'), isNull);
      expect(AuthValidators.email('  a.b+c@mail.co.uk '), isNull);
    });

    test('empty is email_required', () {
      expect(AuthValidators.email('   '), AuthValidators.emailRequired);
      expect(AuthValidators.emailRequired.code, 'email_required');
    });

    test('malformed is email_invalid', () {
      for (final value in ['ann', 'ann@', '@x.com', 'ann@x', 'a b@x.com']) {
        expect(
          AuthValidators.email(value),
          AuthValidators.emailInvalid,
          reason: value,
        );
      }
      expect(AuthValidators.emailInvalid.code, 'email_invalid');
    });
  });

  group('newPassword', () {
    test('accepts 8+ characters with a letter and a number', () {
      expect(AuthValidators.newPassword('abcdefg1'), isNull);
    });

    test('each rule has its own code', () {
      expect(AuthValidators.newPassword('')?.code, 'password_required');
      expect(AuthValidators.newPassword('abc1')?.code, 'password_too_short');
      expect(
        AuthValidators.newPassword('12345678')?.code,
        'password_missing_letter',
      );
      expect(
        AuthValidators.newPassword('abcdefgh')?.code,
        'password_missing_number',
      );
    });
  });

  test('existingPassword only requires a value', () {
    expect(AuthValidators.existingPassword('x'), isNull);
    expect(
      AuthValidators.existingPassword(''),
      AuthValidators.passwordRequired,
    );
  });

  group('displayName', () {
    test('2 to 50 characters after trimming', () {
      expect(AuthValidators.displayName('Al'), isNull);
      expect(AuthValidators.displayName('a' * 50), isNull);
      expect(AuthValidators.displayName(' A ')?.code, 'display_name_too_short');
      expect(
        AuthValidators.displayName('a' * 51)?.code,
        'display_name_too_long',
      );
    });

    test('counts characters, not UTF-16 units', () {
      expect(AuthValidators.displayName('😀😀'), isNull);
    });
  });
}
