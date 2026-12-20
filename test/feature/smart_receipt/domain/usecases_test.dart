import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/ensure_verified_user.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/add_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/delete_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_all_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_monthly_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_receipt_by_id.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/parse_voice_expense.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/pick_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/scan_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/update_receipt.dart';

import 'package:smart_receipt/feature/smart_receipt/domain/usecases/watch_receipts.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fakes.dart';

ResepItem receipt({
  int? id,
  double price = 100,
  required DateTime date,
  bool? isIncome,
}) => ResepItem(
  id: id?.toString(),
  title: 'Shop $id',
  price: price,
  category: AppCategories.otherExpense,
  dateTime: date,
  isIncome: isIncome,
);

void main() {
  const dbFailure = DatabaseFailure(technicalMessage: 'disk full');

  group('receipt CRUD use cases', () {
    late FakeReceiptRepository repo;
    setUp(() => repo = FakeReceiptRepository());

    test('AddReceipt, GetAllReceipts, UpdateReceipt, DeleteReceipt', () async {
      final item = receipt(id: 1, date: DateTime(2026, 12, 1));
      expect((await AddReceipt(repo)(item)).isSuccess, isTrue);
      expect((await GetAllReceipts(repo)(const NoParams())).getOrNull(), [
        item,
      ]);

      final edited = receipt(id: 1, price: 999, date: DateTime(2026, 12, 1));
      expect((await UpdateReceipt(repo)(edited)).isSuccess, isTrue);
      expect(repo.items.single.price, 999);

      expect((await DeleteReceipt(repo)('1')).isSuccess, isTrue);
      expect(repo.items, isEmpty);
    });

    test('repository failures are passed through unchanged', () async {
      repo.failure = dbFailure;
      final item = receipt(id: 1, date: DateTime(2026));
      expect(await AddReceipt(repo)(item), const Err<void>(dbFailure));
      expect(
        (await GetAllReceipts(repo)(const NoParams())).failureOrNull(),
        dbFailure,
      );
      expect((await UpdateReceipt(repo)(item)).failureOrNull(), dbFailure);
      expect((await DeleteReceipt(repo)('1')).failureOrNull(), dbFailure);
    });
  });

  group('GetReceiptById', () {
    test('returns the receipt when it exists', () async {
      final item = receipt(id: 5, date: DateTime(2026));
      final repo = FakeReceiptRepository([item]);
      expect(await GetReceiptById(repo)('5'), Success(item));
    });

    test('returns a not-found ValidationFailure when missing', () async {
      final result = await GetReceiptById(FakeReceiptRepository())('5');
      expect(result.failureOrNull(), GetReceiptById.notFound);
    });

    test('passes repository failures through', () async {
      final repo = FakeReceiptRepository()..failure = dbFailure;
      expect((await GetReceiptById(repo)('5')).failureOrNull(), dbFailure);
    });
  });

  group('GetMonthlySummary', () {
    final now = DateTime(2026, 12, 20);

    test('sums this month and last month expenses, ignores income', () async {
      final repo = FakeReceiptRepository([
        receipt(id: 1, price: 1000, date: DateTime(2026, 12, 1)),
        receipt(id: 2, price: 500, date: DateTime(2026, 12, 19)),
        receipt(
          id: 3,
          price: 9999,
          date: DateTime(2026, 12, 2),
          isIncome: true,
        ),
        receipt(id: 4, price: 750, date: DateTime(2026, 11, 30)),
        receipt(id: 5, price: 300, date: DateTime(2025, 12, 5)),
      ]);
      final settings = FakeSettingsRepository(
        const UserSettings(monthlyBudget: 3000, userName: 'A'),
      );
      final summary = (await GetMonthlySummary(
        repo,
        settings,
        clock: () => now,
      )(const NoParams())).getOrNull()!;

      expect(summary.totalSpentThisMonth, 1500);
      expect(summary.previousMonthSpent, 750);
      expect(summary.budgetLimit, 3000);
      expect(summary.currentMonthName, 'December');
    });

    test('January compares with December of the previous year', () async {
      final repo = FakeReceiptRepository([
        receipt(id: 1, price: 200, date: DateTime(2026, 12, 31)),
      ]);
      final summary = (await GetMonthlySummary(
        repo,
        FakeSettingsRepository(),
        clock: () => DateTime(2027, 1, 10),
      )(const NoParams())).getOrNull()!;
      expect(summary.previousMonthSpent, 200);
      expect(summary.totalSpentThisMonth, 0);
    });

    test('uses the default 180000 budget from settings', () async {
      final summary = (await GetMonthlySummary(
        FakeReceiptRepository(),
        FakeSettingsRepository(),
        clock: () => now,
      )(const NoParams())).getOrNull()!;
      expect(summary.budgetLimit, 180000);
    });

    test('fails when receipts or settings fail', () async {
      final badReceipts = FakeReceiptRepository()..failure = dbFailure;
      expect(
        (await GetMonthlySummary(badReceipts, FakeSettingsRepository())(
          const NoParams(),
        )).failureOrNull(),
        dbFailure,
      );
      final badSettings = FakeSettingsRepository()..failure = dbFailure;
      expect(
        (await GetMonthlySummary(FakeReceiptRepository(), badSettings)(
          const NoParams(),
        )).failureOrNull(),
        dbFailure,
      );
    });
  });

  test('GetUserSettings returns the repository settings', () async {
    expect(
      await GetUserSettings(FakeSettingsRepository())(const NoParams()),
      const Success(FakeSettingsRepository.named),
    );
  });

  group('AI use cases', () {
    final item = receipt(id: 1, date: DateTime(2026));
    final verified = EnsureVerifiedUser(
      FakeAuthRepository(currentUser: verifiedUser),
    );
    final unverified = EnsureVerifiedUser(
      FakeAuthRepository(currentUser: unverifiedUser),
    );
    final signedOut = EnsureVerifiedUser(FakeAuthRepository());

    test(
      'ScanReceiptImage refuses an unverified user without calling AI',
      () async {
        final ai = FakeReceiptAiRepository(Success(item));
        final result = await ScanReceiptImage(ai, unverified)('/tmp/r.jpg');
        expect(
          result.failureOrNull(),
          isA<AuthFailure>().having(
            (f) => f.reason,
            'reason',
            AuthFailureReason.emailNotVerified,
          ),
        );
        expect(ai.scannedPaths, isEmpty);
      },
    );

    test(
      'ParseVoiceExpense refuses a signed-out user without calling AI',
      () async {
        final ai = FakeReceiptAiRepository(Success(item));
        final result = await ParseVoiceExpense(ai, signedOut)('lunch 500');
        expect(
          result.failureOrNull(),
          isA<AuthFailure>().having(
            (f) => f.reason,
            'reason',
            AuthFailureReason.notSignedIn,
          ),
        );
        expect(ai.parsedTexts, isEmpty);
      },
    );

    test('ScanReceiptImage forwards the image path', () async {
      final ai = FakeReceiptAiRepository(Success(item));
      expect(await ScanReceiptImage(ai, verified)('/tmp/r.jpg'), Success(item));
      expect(ai.scannedPaths, ['/tmp/r.jpg']);
    });

    test('ParseVoiceExpense trims the text before parsing', () async {
      final ai = FakeReceiptAiRepository(Success(item));
      expect(
        await ParseVoiceExpense(ai, verified)('  lunch 500  '),
        Success(item),
      );
      expect(ai.parsedTexts, ['lunch 500']);
    });

    test('ParseVoiceExpense rejects empty text without calling AI', () async {
      final ai = FakeReceiptAiRepository(Success(item));
      final result = await ParseVoiceExpense(ai, verified)('   ');
      expect(result.failureOrNull(), ParseVoiceExpense.emptyText);
      expect(ai.parsedTexts, isEmpty);
    });

    test('PickReceiptImage forwards the source and a cancel', () async {
      final images = FakeReceiptImageRepository(const Success(null));
      expect(
        await PickReceiptImage(images)(ReceiptImageSource.gallery),
        const Success<String?>(null),
      );
      expect(images.lastSource, ReceiptImageSource.gallery);
    });
  });

  test('WatchReceipts streams the repository', () async {
    final repo = FakeReceiptRepository([receipt(id: 1, date: DateTime(2026))]);
    final first = await WatchReceipts(repo)().first;
    expect(first.getOrNull(), hasLength(1));
  });

  test('GetMonthlySummary.summarize works on loaded receipts', () {
    final summary = GetMonthlySummary(
      FakeReceiptRepository(),
      FakeSettingsRepository(),
      clock: () => DateTime(2026, 12, 20),
    ).summarize([receipt(id: 1, price: 40, date: DateTime(2026, 12, 2))], 100);
    expect(summary.totalSpentThisMonth, 40);
    expect(summary.budgetLimit, 100);
  });
}
