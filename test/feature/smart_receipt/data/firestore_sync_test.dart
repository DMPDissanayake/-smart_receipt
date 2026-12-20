import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/core/ui/category_icons.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_firestore_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/settings_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';

import '../../../helpers/auth_data_fakes.dart';
import '../../../helpers/cloud_fakes.dart';

/// What Firestore hands back for a written map: timestamps stay Timestamps,
/// server-time sentinels become a server timestamp.
Map<String, dynamic> stored(Map<String, dynamic> written) => {
  for (final entry in written.entries)
    entry.key: entry.value is FieldValue
        ? Timestamp.fromDate(DateTime(2026, 12, 21))
        : entry.value,
};

ResepItem receipt({String? id, String title = 'Keells', bool? isIncome}) =>
    ResepItem(
      id: id,
      title: title,
      price: 2450.5,
      category: AppCategories.expenseCategories.first,
      dateTime: DateTime(2026, 12, 18, 9, 30),
      description: 'weekly',
      isIncome: isIncome,
    );

void main() {
  group('ReceiptFirestoreMapper', () {
    test('entity -> document -> entity keeps every field', () {
      final item = receipt(id: 'r1', isIncome: false);
      final doc = ReceiptFirestoreMapper.toNewDocument(item);
      expect(doc[ReceiptFirestoreMapper.category], 'Groceries / Supermarket');
      expect(doc[ReceiptFirestoreMapper.dateTime], isA<Timestamp>());
      expect(doc[ReceiptFirestoreMapper.createdAt], isA<FieldValue>());
      expect(doc[ReceiptFirestoreMapper.updatedAt], isA<FieldValue>());
      expect(ReceiptFirestoreMapper.fromDocument('r1', stored(doc)), item);
    });

    test('stores only the canonical category name, never icon data', () {
      final doc = ReceiptFirestoreMapper.toNewDocument(receipt());
      expect(doc.keys, isNot(contains('iconCodePoint')));
      expect(doc.values.whereType<int>(), isEmpty);
    });

    test('a fixed createdAt makes the document deterministic', () {
      final doc = ReceiptFirestoreMapper.toNewDocument(
        receipt(),
        created: DateTime(2025, 1, 2),
      );
      expect(
        doc[ReceiptFirestoreMapper.createdAt],
        Timestamp.fromDate(DateTime(2025, 1, 2)),
      );
    });

    test('updates keep createdAt and default isIncome to false', () {
      final update = ReceiptFirestoreMapper.toUpdate(receipt(id: 'r1'));
      expect(update.containsKey(ReceiptFirestoreMapper.createdAt), isFalse);
      expect(update[ReceiptFirestoreMapper.isIncome], isFalse);
    });

    test('legacy "Other" is stored and read as Other Expense', () {
      final legacy = ReceiptMapper.toEntity(legacyRow(1, category: 'Other'));
      final doc = ReceiptFirestoreMapper.toNewDocument(legacy);
      expect(doc[ReceiptFirestoreMapper.category], 'Other Expense');
      expect(
        ReceiptFirestoreMapper.fromDocument('x', stored(doc)).category,
        AppCategories.otherExpense,
      );
      expect(
        ReceiptFirestoreMapper.fromDocument('x', {
          'category': 'Other',
        }).category,
        AppCategories.otherExpense,
      );
    });

    test(
      'old icon data with an unknown name resolves to a built-in category',
      () {
        final legacy = ReceiptMapper.toEntity(
          legacyRow(
            2,
            category: 'Food & Dining',
            iconCodePoint: CategoryIcons.forKey('dining').codePoint,
          ),
        );
        final doc = ReceiptFirestoreMapper.toNewDocument(legacy);
        expect(doc[ReceiptFirestoreMapper.category], 'Dining & Food');
        final back = ReceiptFirestoreMapper.fromDocument('x', stored(doc));
        expect(back.category, AppCategories.byName('Dining & Food'));
        expect(back.title, 'Legacy 2');
      },
    );

    test('canonicalCategoryName for income, custom and unknown names', () {
      expect(
        ReceiptFirestoreMapper.canonicalCategoryName(
          AppCategories.incomeCategories.first,
        ),
        'Salary / Wages',
      );
      expect(
        ReceiptFirestoreMapper.canonicalCategoryName(
          const Category(
            name: 'Something odd',
            iconKey: 'x',
            colorValue: 0,
            description: '',
          ),
        ),
        'Other Expense',
      );
    });

    test('missing or mistyped fields read safely', () {
      final item = ReceiptFirestoreMapper.fromDocument('x', {
        'title': 5,
        'price': 'lots',
        'category': 3,
        'dateTime': 'yesterday',
        'description': 1,
        'isIncome': 'yes',
      });
      expect(item.title, '');
      expect(item.price, 0);
      expect(item.category, AppCategories.otherExpense);
      expect(item.dateTime, DateTime.fromMillisecondsSinceEpoch(0));
      expect(item.description, isNull);
      expect(item.isIncome, isFalse);
      expect(
        ReceiptFirestoreMapper.fromDocument('x', {
          'dateTime': DateTime(2026),
          'price': 3,
        }),
        isA<ResepItem>()
            .having((i) => i.dateTime, 'dateTime', DateTime(2026))
            .having((i) => i.price, 'price', 3.0),
      );
    });
  });

  group('ReceiptRepositoryImpl (Firestore)', () {
    late FakeReceiptCloud cloud;
    late FakeSession session;
    late ReceiptRepositoryImpl repository;

    setUp(() {
      cloud = FakeReceiptCloud();
      session = FakeSession(ann);
      repository = ReceiptRepositoryImpl(cloud, session);
    });

    test('add creates a new expense document with a fresh id', () async {
      final result = await repository.addReceipt(
        receipt(id: 'ignored', isIncome: true),
      );
      expect(result.isSuccess, isTrue);
      expect(cloud.writes, ['set:ann/auto-0']);
      final all = (await repository.getAllReceipts()).getOrNull()!;
      expect(all.single.id, 'auto-0');
      expect(all.single.isIncome, isFalse);
    });

    test('get by id, update (merge) and delete', () async {
      await repository.addReceipt(receipt());
      expect(
        (await repository.getReceiptById('auto-0')).getOrNull()?.title,
        'Keells',
      );
      expect(
        await repository.getReceiptById('nope'),
        const Success<ResepItem?>(null),
      );
      await repository.updateReceipt(receipt(id: 'auto-0', title: 'Edited'));
      expect(cloud.writes.last, 'merge:ann/auto-0');
      expect(cloud.docsOf('ann')['auto-0']?['title'], 'Edited');
      expect(cloud.docsOf('ann')['auto-0']?.containsKey('createdAt'), isTrue);
      await repository.deleteReceipt('auto-0');
      expect(cloud.docsOf('ann'), isEmpty);
    });

    test('update without an id fails without writing', () async {
      final result = await repository.updateReceipt(receipt());
      expect(result.failureOrNull(), isA<DatabaseFailure>());
      expect(cloud.writes, isEmpty);
    });

    test('data is scoped by the signed-in uid on every call', () async {
      await repository.addReceipt(receipt(title: 'Ann receipt'));
      session.currentUser = bob;
      expect((await repository.getAllReceipts()).getOrNull(), isEmpty);
      await repository.addReceipt(receipt(title: 'Bob receipt'));
      expect(cloud.docsOf('ann'), hasLength(1));
      expect(cloud.docsOf('bob'), hasLength(1));
    });

    test(
      'signed out: every call is notSignedIn and nothing is written',
      () async {
        session.currentUser = null;
        final results = [
          await repository.addReceipt(receipt()),
          await repository.getAllReceipts(),
          await repository.getReceiptById('x'),
          await repository.updateReceipt(receipt(id: 'x')),
          await repository.deleteReceipt('x'),
          await repository.watchReceipts().first,
        ];
        for (final result in results) {
          expect(
            (result.failureOrNull()! as AuthFailure).reason,
            AuthFailureReason.notSignedIn,
          );
        }
        expect(cloud.writes, isEmpty);
      },
    );

    test('watch emits the receipts, every change, and errors as Err', () async {
      final expectation = expectLater(
        repository.watchReceipts(),
        emitsInOrder([
          isA<Success<List<ResepItem>>>().having(
            (r) => r.value,
            'value',
            isEmpty,
          ),
          isA<Success<List<ResepItem>>>().having(
            (r) => r.value.single.title,
            'title',
            'Keells',
          ),
          isA<Err<List<ResepItem>>>().having(
            (r) => r.failure,
            'failure',
            isA<NetworkFailure>(),
          ),
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await repository.addReceipt(receipt());
      cloud.failWatch('ann', const NetworkException('offline'));
      await expectation;
    });

    test('cloud errors become failures', () async {
      cloud.errors['getAll'] = const NetworkException('offline');
      expect(
        (await repository.getAllReceipts()).failureOrNull(),
        isA<NetworkFailure>(),
      );
      cloud.errors['write'] = const CacheException('aborted');
      expect(
        (await repository.addReceipt(receipt())).failureOrNull(),
        isA<DatabaseFailure>(),
      );
    });
  });

  group('SettingsRepositoryImpl (profile document)', () {
    late CallLog log;
    late FakeUserProfileDataSource profiles;
    late FakeSession session;
    late SettingsRepositoryImpl repository;

    setUp(() {
      log = [];
      profiles = FakeUserProfileDataSource(log);
      session = FakeSession(ann);
      repository = SettingsRepositoryImpl(profiles, session);
    });

    test('reads budget and name from users/{uid}', () async {
      profiles.profiles['ann'] = const UserProfile(
        displayName: 'Ann L',
        email: 'ann@x.co',
        budget: 5000,
      );
      expect(
        await repository.getSettings(),
        const Success(UserSettings(monthlyBudget: 5000, userName: 'Ann L')),
      );
      expect(log, ['getProfile']);
    });

    test('a missing profile is created with defaults', () async {
      final result = await repository.getSettings();
      expect(
        result,
        Success(
          UserSettings(
            monthlyBudget: UserSettings.defaults.monthlyBudget,
            userName: 'Ann',
          ),
        ),
      );
      expect(log, ['getProfile', 'ensureProfile']);
      expect(profiles.profiles['ann']?.email, 'ann@x.co');
    });

    test('empty profile name and budget fall back', () async {
      profiles.profiles['ann'] = const UserProfile(displayName: '', email: '');
      final settings = (await repository.getSettings()).getOrNull()!;
      expect(settings.userName, 'Ann');
      expect(settings.monthlyBudget, UserSettings.defaults.monthlyBudget);
      session.currentUser = const SessionUser(uid: 'ann');
      expect((await repository.getSettings()).getOrNull()?.userName, '');
    });

    test('signed out or offline become failures', () async {
      profiles.errors['getProfile'] = const NetworkException('offline');
      expect(
        (await repository.getSettings()).failureOrNull(),
        isA<NetworkFailure>(),
      );
      session.currentUser = null;
      expect(
        (await repository.getSettings()).failureOrNull(),
        isA<AuthFailure>(),
      );
    });
  });
}
