import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_parser.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

void main() {
  final now = DateTime(2026, 12, 20);

  test('parses a complete AI response', () {
    final item = parseReceiptJson(
      '{"merchant_name": "Cargills Food City", "total_amount": 3420.50, '
      '"date": "2026-12-18", "category": "Groceries / Supermarket"}',
      now: now,
    );
    expect(item.title, 'Cargills Food City');
    expect(item.price, 3420.50);
    expect(item.dateTime, DateTime(2026, 12, 18));
    expect(item.category.name, 'Groceries / Supermarket');
  });

  test('uses safe defaults for missing or unknown fields', () {
    final item = parseReceiptJson(
      '{"merchant_name": "", "total_amount": null, "date": "", '
      '"category": "Pets"}',
      now: now,
    );
    expect(item.title, 'Unknown Merchant');
    expect(item.price, 0.0);
    expect(item.dateTime, now);
    expect(item.category, AppCategories.otherExpense);
  });

  test('accepts an amount sent as a string and ignores a bad date', () {
    final item = parseReceiptJson(
      '{"merchant_name": "Uber", "total_amount": "890", "date": "soon", '
      '"category": "Transportation & Fuel"}',
      now: now,
    );
    expect(item.price, 890.0);
    expect(item.dateTime, now);
  });

  test('throws ParseException for empty or invalid responses', () {
    for (final input in [null, '', '   ', 'not json', '[1, 2]']) {
      expect(
        () => parseReceiptJson(input, now: now),
        throwsA(isA<ParseException>()),
        reason: 'input: $input',
      );
    }
  });
}
