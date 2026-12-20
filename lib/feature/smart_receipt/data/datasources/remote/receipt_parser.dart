import 'dart:convert';

import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Parses the JSON the receipt AI returns into a [ResepItem].
///
/// Expected shape:
/// `{"merchant_name": "...", "total_amount": 0.0, "date": "YYYY-MM-DD", "category": "..."}`
///
/// Missing or invalid fields fall back to safe defaults: "Unknown Merchant",
/// 0.0, [now] (today), and the "Other Expense" category.
///
/// Pure function: throws [ParseException] for empty, invalid or non-object
/// JSON and has no other side effects.
ResepItem parseReceiptJson(String? responseText, {DateTime? now}) {
  final today = now ?? DateTime.now();

  if (responseText == null || responseText.trim().isEmpty) {
    throw const ParseException('AI returned an empty response');
  }

  final Object? decoded;
  try {
    decoded = jsonDecode(responseText);
  } on FormatException catch (error) {
    throw ParseException('AI returned invalid JSON', cause: error);
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ParseException('AI returned JSON that is not an object');
  }

  final merchant = decoded['merchant_name']?.toString().trim() ?? '';
  final amount = decoded['total_amount'];
  final dateText = decoded['date']?.toString() ?? '';

  return ResepItem(
    title: merchant.isEmpty ? 'Unknown Merchant' : merchant,
    price: amount is num
        ? amount.toDouble()
        : double.tryParse(amount?.toString() ?? '') ?? 0.0,
    category: AppCategories.matchExpenseCategory(
      decoded['category']?.toString(),
    ),
    dateTime: dateText.isEmpty ? today : DateTime.tryParse(dateText) ?? today,
  );
}
