import 'dart:convert';

import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

/// Thrown when the AI response can't be turned into a receipt.
class ReceiptParseException implements Exception {
  final String message;
  const ReceiptParseException(this.message);

  @override
  String toString() => message;
}

/// Parses the JSON the receipt AI returns into a [ResepItem].
///
/// Expected shape:
/// `{"merchant_name": "...", "total_amount": 0.0, "date": "YYYY-MM-DD", "category": "..."}`
///
/// Missing or invalid fields fall back to safe defaults: "Unknown Merchant",
/// 0.0, [now] (today), and the "Other Expense" category.
ResepItem parseReceiptJson(String? responseText, {DateTime? now}) {
  final today = now ?? DateTime.now();

  if (responseText == null || responseText.trim().isEmpty) {
    throw const ReceiptParseException('AI received an empty response.');
  }

  final Object? decoded;
  try {
    decoded = jsonDecode(responseText);
  } on FormatException {
    throw const ReceiptParseException('AI returned data that is not valid JSON.');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ReceiptParseException('AI returned data in an unexpected format.');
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
