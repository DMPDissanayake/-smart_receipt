import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/auth/data/datasources/google_sign_in_client.dart';
import 'package:smart_receipt/feature/auth/data/datasources/local_user_state.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';

void main() {
  test('only an explicit Google cancel is silent', () {
    for (final code in GoogleSignInExceptionCode.values) {
      expect(
        googleSignInErrorCode(code),
        code == GoogleSignInExceptionCode.canceled
            ? AuthException.googleSignInCancelled
            : AuthException.googleSignInFailed,
        reason: code.name,
      );
    }
  });

  group('CompositeLocalUserState', () {
    test(
      'runs every step even when one fails, then throws the first error',
      () async {
        final ran = <int>[];
        final state = CompositeLocalUserState([
          () async => ran.add(1),
          () async => throw StateError('first'),
          () async => throw StateError('second'),
          () async => ran.add(4),
        ]);
        await expectLater(
          state.clear(),
          throwsA(
            isA<StateError>().having((e) => e.message, 'message', 'first'),
          ),
        );
        expect(ran, [1, 4]);
      },
    );

    test('succeeds when every step does', () async {
      await const CompositeLocalUserState([]).clear();
    });
  });

  group('UserProfileMapper', () {
    test('round trip', () {
      const profile = UserProfile(
        displayName: 'Ann',
        email: 'ann@example.com',
        photoUrl: 'https://x/p.png',
        budget: 1500,
        legacyMigrated: true,
      );
      expect(
        UserProfileMapper.fromMap(UserProfileMapper.toNewDocument(profile)),
        profile,
      );
    });

    test('missing or mistyped fields fall back safely', () {
      expect(
        UserProfileMapper.fromMap({
          'displayName': 3,
          'budget': '100',
          'legacyMigrated': 'yes',
        }),
        const UserProfile(displayName: '', email: ''),
      );
      expect(UserProfileMapper.fromMap({'budget': 120}).budget, 120.0);
    });
  });
}
