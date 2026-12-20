import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/error/failure_presentation.dart';
import 'package:smart_receipt/shared/widgets/error_view.dart';

import '../helpers/app_harness.dart';

void main() {
  setUpAll(loadPoppins);

  group('presentFailure', () {
    test('maps every failure type to a title, its safe message and action', () {
      final cases = <Failure, (String, FailureAction)>{
        const NetworkFailure(): ('No internet connection', FailureAction.retry),
        const TimeoutFailure(): ('Request timed out', FailureAction.retry),
        const AiFailure(): ('AI service unavailable', FailureAction.retry),
        const ParseFailure(): (
          "Couldn't read the receipt",
          FailureAction.retry,
        ),
        const PermissionFailure(): (
          'Permission needed',
          FailureAction.openSettings,
        ),
        const DatabaseFailure(): ('Storage problem', FailureAction.retry),
        const ValidationFailure(userMessage: 'Bad'): (
          'Check your input',
          FailureAction.none,
        ),
        const UnknownFailure(): ('Something went wrong', FailureAction.retry),
      };
      cases.forEach((failure, expected) {
        final view = presentFailure(failure);
        expect(view.title, expected.$1);
        expect(view.action, expected.$2);
        expect(view.message, failure.userMessage);
      });
    });

    test('AuthFailure titles and actions', () {
      final cases = <AuthFailureReason, (String, FailureAction)>{
        AuthFailureReason.invalidCredentials: (
          'Sign-in problem',
          FailureAction.none,
        ),
        AuthFailureReason.emailNotVerified: (
          'Verify your email',
          FailureAction.none,
        ),
        AuthFailureReason.requiresRecentLogin: (
          'Confirm it is you',
          FailureAction.none,
        ),
        AuthFailureReason.accountDeletionIncomplete: (
          'Account not deleted',
          FailureAction.retry,
        ),
        AuthFailureReason.signInFailed: (
          'Sign-in problem',
          FailureAction.retry,
        ),
      };
      cases.forEach((reason, expected) {
        final failure = AuthFailure(reason);
        final view = presentFailure(failure);
        expect(view.title, expected.$1, reason: reason.name);
        expect(view.action, expected.$2, reason: reason.name);
        expect(view.message, failure.userMessage);
      });
    });

    test('never shows the technical message', () {
      const failure = UnknownFailure(technicalMessage: 'StateError: secret');
      final view = presentFailure(failure);
      expect('${view.title} ${view.message}', isNot(contains('secret')));
    });

    test('action labels', () {
      expect(failureActionLabel(FailureAction.retry), 'Retry');
      expect(failureActionLabel(FailureAction.openSettings), 'Open settings');
      expect(failureActionLabel(FailureAction.none), isNull);
    });
  });

  group('ErrorView', () {
    testWidgets('offline: shows the message and Retry calls onRetry', (
      tester,
    ) async {
      usePhoneSize(tester);
      var retries = 0;
      await tester.pumpWidget(
        wrapWidget(
          ErrorView(failure: const NetworkFailure(), onRetry: () => retries++),
        ),
      );
      expect(find.text('No internet connection'), findsOneWidget);
      expect(find.textContaining('Check your connection'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });

    testWidgets('permission: offers Open settings', (tester) async {
      usePhoneSize(tester);
      var opened = 0;
      await tester.pumpWidget(
        wrapWidget(
          ErrorView(
            failure: const PermissionFailure(),
            openSettings: () async => opened++,
          ),
        ),
      );
      await tester.tap(find.text('Open settings'));
      expect(opened, 1);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('validation: no action button', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        wrapWidget(
          const ErrorView(failure: ValidationFailure(userMessage: 'Bad')),
        ),
      );
      expect(find.text('Bad'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Open settings'), findsNothing);
    });
  });

  group('showFailureSnackBar', () {
    Future<ScaffoldMessengerState> pumpMessenger(WidgetTester tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(wrapWidget(const SizedBox()));
      return tester.state<ScaffoldMessengerState>(
        find.byType(ScaffoldMessenger),
      );
    }

    testWidgets('timeout: message with a working Retry action', (tester) async {
      final messenger = await pumpMessenger(tester);
      var retries = 0;
      showFailureSnackBar(
        messenger,
        const TimeoutFailure(),
        onRetry: () => retries++,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('took too long'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });

    testWidgets('permission: Open settings action', (tester) async {
      final messenger = await pumpMessenger(tester);
      var opened = 0;
      showFailureSnackBar(
        messenger,
        const PermissionFailure(),
        openSettings: () async => opened++,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open settings'));
      expect(opened, 1);
    });

    testWidgets('no Retry action when no callback is given', (tester) async {
      final messenger = await pumpMessenger(tester);
      showFailureSnackBar(messenger, const NetworkFailure());
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });
  });
}
