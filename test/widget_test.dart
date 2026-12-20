import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/app/smart_resept.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

/// In-memory repository so the app can run without Isar or the network.
class FakeReceiptRepository implements ReceiptRepository {
  final List<ResepItem> items;
  FakeReceiptRepository(this.items);

  @override
  Future<List<ResepItem>> getAllReceipts() async => List.of(items);

  @override
  Future<void> addReceipt(ResepItem receipt) async => items.add(receipt);

  @override
  Future<ResepItem?> getReceiptById(int id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> updateReceipt(ResepItem receipt) async {}

  @override
  Future<void> deleteReceipt(int id) async =>
      items.removeWhere((item) => item.id == id);
}

/// Loads the app's real Poppins font so text is measured as on a device
/// (the test default font draws every glyph as a full square).
Future<void> loadPoppins() async {
  final loader = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('fonts/Poppins-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(loadPoppins);

  setUp(() async {
    await sl.reset();
    final repository = FakeReceiptRepository([
      ResepItem(
        id: 1,
        title: 'Keells Super',
        price: 2450,
        category: AppCategories.matchExpenseCategory('Groceries / Supermarket'),
        dateTime: DateTime.now(),
      ),
    ]);
    sl.registerSingleton<ReceiptRepository>(repository);
    sl.registerFactory<ReceiptBloc>(() => ReceiptBloc(sl<ReceiptRepository>()));
  });

  tearDown(() => sl.reset());

  testWidgets('app starts on the home screen and shows saved receipts', (
    tester,
  ) async {
    // The app's design size (ScreenUtil designSize 375 x 812).
    tester.view.physicalSize = const Size(375, 812) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SmartResept());
    await tester.pumpAndSettle();

    expect(find.text('Scan Receipt'), findsOneWidget);
    expect(find.text('Add Manually'), findsOneWidget);
    expect(find.text('Voice Note'), findsOneWidget);
    expect(find.text('Recent Transactions (1)'), findsOneWidget);
    expect(find.text('Keells Super'), findsOneWidget);
  });
}
