import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/add_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/delete_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_all_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_monthly_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_receipt_by_id.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/update_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/watch_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';

import '../../../helpers/fakes.dart';

// bloc_test can't be resolved with this SDK and isar_generator, so these tests
// use flutter_test's stream matchers, which check the same emitted states.

final now = DateTime(2026, 12, 20);

ResepItem item(int id, {double price = 100}) => ResepItem(
  id: '$id',
  title: 'Shop $id',
  price: price,
  category: AppCategories.otherExpense,
  dateTime: DateTime(2026, 12, 10),
);

void main() {
  const dbFailure = DatabaseFailure(technicalMessage: 'disk full');
  late FakeReceiptRepository repo;
  late FakeSettingsRepository settings;
  late ReceiptBloc bloc;

  ReceiptBloc build() => ReceiptBloc(
    getAllReceipts: GetAllReceipts(repo),
    watchReceipts: WatchReceipts(repo),
    addReceipt: AddReceipt(repo),
    updateReceipt: UpdateReceipt(repo),
    deleteReceipt: DeleteReceipt(repo),
    getReceiptById: GetReceiptById(repo),
    getMonthlySummary: GetMonthlySummary(repo, settings, clock: () => now),
    getUserSettings: GetUserSettings(settings),
  );

  setUp(() {
    repo = FakeReceiptRepository([item(1)]);
    settings = FakeSettingsRepository();
    bloc = build();
  });

  tearDown(() => bloc.close());

  test('starts in ReceiptInitial', () {
    expect(bloc.state, const ReceiptInitial());
  });

  test('LoadReceiptsEvent emits loading then the receipts', () async {
    bloc.add(const LoadReceiptsEvent());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const ReceiptLoading(),
        ReceiptLoaded([item(1)]),
      ]),
    );
  });

  test('LoadReceiptsEvent emits a ReceiptError carrying the Failure', () async {
    repo.failure = dbFailure;
    bloc.add(const LoadReceiptsEvent());
    await expectLater(
      bloc.stream,
      emitsInOrder([const ReceiptLoading(), const ReceiptError(dbFailure)]),
    );
  });

  test('AddReceiptEvent reports success, then reloads receipts and summary '
      'without a loading state', () async {
    bloc.add(AddReceiptEvent(item(2)));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const ReceiptOperationState.success('Receipt added successfully!'),
        ReceiptLoaded([item(1), item(2)]),
        isA<HomeSummaryLoaded>().having(
          (s) => s.summary.totalSpentThisMonth,
          'total',
          200,
        ),
      ]),
    );
  });

  test('one write reads the receipts exactly twice (list + summary)', () async {
    bloc.add(AddReceiptEvent(item(2)));
    await bloc.stream.firstWhere((s) => s is HomeSummaryLoaded);
    expect(repo.getAllCalls, 2);
  });

  test('a failed write emits the Failure and does not reload', () async {
    repo.failure = dbFailure;
    bloc.add(UpdateReceiptEvent(item(1)));
    await expectLater(
      bloc.stream,
      emits(const ReceiptOperationState.failure(dbFailure)),
    );
    await bloc.close();
    expect(repo.getAllCalls, 0);
  });

  test('UpdateReceiptEvent and DeleteReceiptEvent report success', () async {
    bloc.add(UpdateReceiptEvent(item(1, price: 5)));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const ReceiptOperationState.success('Receipt updated successfully!'),
        ReceiptLoaded([item(1, price: 5)]),
        isA<HomeSummaryLoaded>(),
      ]),
    );
    bloc.add(const DeleteReceiptEvent('1'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const ReceiptOperationState.success('Receipt deleted successfully!'),
        const ReceiptLoaded([]),
        isA<HomeSummaryLoaded>(),
      ]),
    );
  });

  test('GetReceiptByIdEvent emits the receipt or not-found', () async {
    bloc.add(const GetReceiptByIdEvent('1'));
    await expectLater(
      bloc.stream,
      emitsInOrder([const ReceiptLoading(), SingleReceiptLoaded(item(1))]),
    );
    bloc.add(const GetReceiptByIdEvent('99'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const ReceiptLoading(),
        const ReceiptError(GetReceiptById.notFound),
      ]),
    );
  });

  test('LoadHomeSummaryEvent emits the summary and the user name', () async {
    bloc.add(const LoadHomeSummaryEvent());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const ReceiptLoading(),
        const HomeSummaryLoaded(
          ExpenseSummary(
            totalSpentThisMonth: 100,
            previousMonthSpent: 0,
            budgetLimit: 180000,
            currentMonthName: 'December',
          ),
          userName: 'Ann Lee',
        ),
      ]),
    );
  });

  test('LoadHomeSummaryEvent emits a ReceiptError on failure', () async {
    settings.failure = dbFailure;
    bloc.add(const LoadHomeSummaryEvent());
    await expectLater(
      bloc.stream,
      emitsInOrder([const ReceiptLoading(), const ReceiptError(dbFailure)]),
    );
  });

  group('WatchReceiptsEvent', () {
    const summaryOf100 = ExpenseSummary(
      totalSpentThisMonth: 100,
      previousMonthSpent: 0,
      budgetLimit: 180000,
      currentMonthName: 'December',
    );

    test('emits loading, then the receipts and summary per snapshot', () async {
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ReceiptLoading(),
          ReceiptLoaded([item(1)]),
          const HomeSummaryLoaded(summaryOf100, userName: 'Ann Lee'),
          ReceiptLoaded([item(1), item(2)]),
          isA<HomeSummaryLoaded>().having(
            (s) => s.summary.totalSpentThisMonth,
            'total',
            200,
          ),
        ]),
      );
      bloc.add(const WatchReceiptsEvent());
      await Future<void>.delayed(Duration.zero);
      await repo.addReceipt(item(2));
      await expectation;
      expect(repo.getAllCalls, 0, reason: 'summary comes from the snapshot');
    });

    test('a write while watching reports success without a reload', () async {
      bloc.add(const WatchReceiptsEvent());
      await bloc.stream.firstWhere((s) => s is HomeSummaryLoaded);
      bloc.add(AddReceiptEvent(item(2)));
      await bloc.stream.firstWhere(
        (s) => s is ReceiptOperationState && s.isSuccess,
      );
      await Future<void>.delayed(Duration.zero);
      expect(repo.getAllCalls, 0);
    });

    test('a broken snapshot listener emits ReceiptError', () async {
      bloc.add(const WatchReceiptsEvent());
      await bloc.stream.firstWhere((s) => s is HomeSummaryLoaded);
      final expectation = expectLater(
        bloc.stream,
        emits(const ReceiptError(NetworkFailure())),
      );
      repo.failWatchers(const NetworkFailure());
      await expectation;
    });

    test('settings that cannot load end the watch with ReceiptError', () async {
      settings.failure = dbFailure;
      bloc.add(const WatchReceiptsEvent());
      await expectLater(
        bloc.stream,
        emitsInOrder([const ReceiptLoading(), const ReceiptError(dbFailure)]),
      );
      expect(repo.watchCalls, 0);
    });

    test(
      'restarting replaces the old subscription (Retry never doubles it)',
      () async {
        bloc.add(const WatchReceiptsEvent());
        await bloc.stream.firstWhere((s) => s is HomeSummaryLoaded);
        bloc.add(const WatchReceiptsEvent());
        await bloc.stream.firstWhere((s) => s is HomeSummaryLoaded);
        expect(repo.watchCalls, 2);
        expect(repo.activeWatchers, 1);
        await bloc.close();
        await Future<void>.delayed(Duration.zero);
        expect(repo.activeWatchers, 0, reason: 'closing the bloc cancels it');
      },
    );
  });
}
