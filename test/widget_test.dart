import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/di/modules/smart_receipt_module.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/home_view.dart';

import 'helpers/app_harness.dart';
import 'helpers/fakes.dart';

/// The app's shared [ReceiptBloc], read from the home screen.
ReceiptBloc homeBloc(WidgetTester tester) =>
    tester.element(find.byType(HomeView)).read<ReceiptBloc>();

ResepItem uber({String? id}) => ResepItem(
  id: id,
  title: 'Uber',
  price: 900,
  category: AppCategories.otherExpense,
  dateTime: DateTime.now(),
);

void main() {
  late FakeReceiptRepository repository;

  setUpAll(loadPoppins);

  setUp(() async {
    await sl.reset();
    repository = FakeReceiptRepository([
      ResepItem(
        id: '1',
        title: 'Keells Super',
        price: 2450,
        category: AppCategories.matchExpenseCategory('Groceries / Supermarket'),
        dateTime: DateTime.now(),
      ),
    ]);
    sl.registerSingleton<ReceiptRepository>(repository);
    sl.registerSingleton<SettingsRepository>(FakeSettingsRepository());
    registerSmartReceiptPresentation(sl);
  });

  tearDown(() => sl.reset());

  testWidgets('app starts on the home screen and shows saved receipts', (
    tester,
  ) async {
    usePhoneSize(tester);

    await tester.pumpWidget(const SmartResept());
    await tester.pumpAndSettle();

    expect(find.text('Scan Receipt'), findsOneWidget);
    expect(find.text('Add Manually'), findsOneWidget);
    expect(find.text('Voice Note'), findsOneWidget);
    expect(find.text('Recent Transactions (1)'), findsOneWidget);
    expect(find.text('Keells Super'), findsOneWidget);
    expect(find.text('Hello, Ann Lee'), findsOneWidget);
  });

  testWidgets('a failed load shows the ErrorView, and Retry reloads', (
    tester,
  ) async {
    usePhoneSize(tester);
    repository.failure = const DatabaseFailure(technicalMessage: 'disk');

    await tester.pumpWidget(const SmartResept());
    await tester.pumpAndSettle();

    expect(find.text('Storage problem'), findsOneWidget);
    expect(find.textContaining('disk'), findsNothing);

    repository.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Storage problem'), findsNothing);
    expect(find.text('Keells Super'), findsOneWidget);
  });

  testWidgets('home does not trigger extra loads after a write', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const SmartResept());
    await tester.pumpAndSettle();
    // Home listens to live receipts instead of loading them.
    expect(repository.watchCalls, 1);
    expect(repository.getAllCalls, 0);

    homeBloc(tester).add(AddReceiptEvent(uber(id: '2')));
    await tester.pumpAndSettle();

    // The snapshot brings the new receipt: no reload, no second listener.
    expect(repository.getAllCalls, 0);
    expect(repository.watchCalls, 1);
    expect(find.text('Recent Transactions (2)'), findsOneWidget);
  });

  testWidgets('a failed write shows one snackbar with the safe message', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const SmartResept());
    await tester.pumpAndSettle();

    repository.failure = const DatabaseFailure(technicalMessage: 'secret');
    homeBloc(tester).add(AddReceiptEvent(uber()));
    await tester.pump();
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.textContaining('Something went wrong while saving'),
      findsOneWidget,
    );
    expect(find.textContaining('secret'), findsNothing);
  });
}
