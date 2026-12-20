import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';

/// AI prompts. The category list comes from [AppCategories], so the prompts,
/// the response schema and the matcher can never drift apart.
class ReceiptPrompts {
  const ReceiptPrompts._();

  static String get _categoryList => AppCategories.expenseCategoryNames
      .map((name) => '   - "$name"')
      .join('\n');

  static const String _outputFormat = '''
Output format JSON schema:
{
  "merchant_name": "String",
  "total_amount": 0.0,
  "date": "YYYY-MM-DD",
  "category": "String"
}''';

  static String image() =>
      '''
You are an expert receipt parser AI. Analyze this receipt image carefully.
Extract the following structured info:
1. merchant_name (String): Name of store. Fallback: "Unknown Merchant".
2. total_amount (double): Total final bill amount paid.
3. date (String): Date formatted as YYYY-MM-DD. Return "" if missing.
4. category (String): Predict best matching category strictly from this list:
$_categoryList

$_outputFormat''';

  static String voice(DateTime today) {
    final todayStr = today.toIso8601String().split('T').first;
    return '''
You are an expert at understanding spoken expense details. Analyze this transcribed text.
The user will describe a purchase. Extract the following structured info:
1. merchant_name (String): Name of the store or service. Fallback: "Unknown Merchant".
2. total_amount (double): Total final bill amount paid.
3. date (String): Date formatted as YYYY-MM-DD.
   - Today's date is $todayStr.
   - If the user says "today", use $todayStr.
   - If they say "yesterday", calculate yesterday's date based on $todayStr.
   - If not mentioned, return "$todayStr".
4. category (String): Predict the best matching category strictly from this list:
$_categoryList

$_outputFormat''';
  }
}
