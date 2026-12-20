import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/resept_item_card.dart';

import '../../../helpers/app_harness.dart';

void main() {
  setUpAll(loadPoppins);

  // 12, 36 and 79 characters: the lengths the analysis report probed. The
  // 36- and 79-character names overflowed by 23 px and 313 px before.
  const names = {
    12: 'Keells Super',
    36: 'Cargills Food City Kandy Road Branch',
    79:
        'Cargills Food City Supermarket and Pharmacy, Kandy Road Branch, '
        'Kiribathgoda LK',
  };

  test('sample names have the probed lengths', () {
    names.forEach((length, name) => expect(name.length, length));
  });

  names.forEach((length, name) {
    testWidgets('$length-character merchant name does not overflow at '
        '375x812', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        wrapWidget(
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ResepItemCard(
                resepItem: ResepItem(
                  title: name,
                  price: 123456.78,
                  category: AppCategories.expenseCategories.first,
                  dateTime: DateTime(2026, 12, 18),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // A RenderFlex overflow is reported as an exception here.
      expect(tester.takeException(), isNull);
      final title = tester.widget<Text>(find.text(name));
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(find.text('LKR 123456.78'), findsOneWidget);
    });
  });
}
