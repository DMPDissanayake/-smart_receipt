import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/resep_item.dart';
import 'package:smart_receipt/utils/app_categories.dart';
import 'package:smart_receipt/utils/app_constants.dart';

class ReceiptScannerService {
  late final GenerativeModel _model;

  ReceiptScannerService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: AppConstants.kGeminiApiKey,
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<ResepItem> processReceiptImage(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception("Selected image file does not exist.");
    }

    final imageBytes = await file.readAsBytes();

    const prompt = '''
      You are an expert receipt parser AI. Analyze this receipt image carefully.
      Extract the following structured info:
      1. merchant_name (String): Name of store. Fallback: "Unknown Merchant".
      2. total_amount (double): Total final bill amount paid.
      3. date (String): Date formatted as YYYY-MM-DD. Return "" if missing.
      4. category (String): Predict best matching category strictly from this list:
         - "Groceries / Supermarket"
         - "Dining & Food"
         - "Transportation & Fuel"
         - "Bills & Utilities"
         - "Shopping & Clothing"
         - "Entertainment & Leisure"
         - "Health & Medical"
         - "Travel & Holidays"
         - "Other Expense"

      Output format JSON schema:
      {
        "merchant_name": "String",
        "total_amount": 0.0,
        "date": "YYYY-MM-DD",
        "category": "String"
      }
    ''';

    final response = await _model.generateContent([
      Content.multi([TextPart(prompt), DataPart('image/jpeg', imageBytes)]),
    ]);

    final String? responseText = response.text;
    if (responseText == null || responseText.isEmpty) {
      throw Exception("AI received an empty response.");
    }

    try {
      final Map<String, dynamic> parsedData = jsonDecode(responseText);

      final String title = parsedData['merchant_name'] ?? 'Unknown Merchant';
      final double price =
          (parsedData['total_amount'] as num?)?.toDouble() ?? 0.0;

      DateTime detectedDate = DateTime.now();
      if (parsedData['date'] != null &&
          parsedData['date'].toString().isNotEmpty) {
        detectedDate =
            DateTime.tryParse(parsedData['date'].toString()) ?? DateTime.now();
      }

      final String aiCategoryName = (parsedData['category'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      final matchedCategory = AppCategories.expenseCategories.firstWhere((cat) {
        final String appCatName = cat.name.trim().toLowerCase();
        return appCatName == aiCategoryName ||
            appCatName.contains(aiCategoryName) ||
            aiCategoryName.contains(appCatName);
      }, orElse: () => AppCategories.expenseCategories.last);

      return ResepItem(
        title: title,
        price: price,
        category: matchedCategory,
        dateTime: detectedDate,
      );
    } catch (e) {
      throw Exception(
        "Failed to parse receipt data. Please try again with a clearer image.",
      );
    }
  }

  Future<ResepItem> processReceiptText(String text) async {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];

    final prompt =
        '''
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
       - "Groceries / Supermarket"
       - "Dining & Food"
       - "Transportation & Fuel"
       - "Bills & Utilities"
       - "Shopping & Clothing"
       - "Entertainment & Leisure"
       - "Health & Medical"
       - "Travel & Holidays"
       - "Other Expense"

    Output format JSON schema:
    {
      "merchant_name": "String",
      "total_amount": 0.0,
      "date": "YYYY-MM-DD",
      "category": "String"
    }
  ''';

    final response = await _model.generateContent([
      Content.multi([TextPart(prompt), TextPart('Transcribed Text: $text')]),
    ]);

    final String? responseText = response.text;
    if (responseText == null || responseText.isEmpty) {
      throw Exception("AI received an empty response.");
    }

    try {
      final Map<String, dynamic> parsedData = jsonDecode(responseText);

      final String title = parsedData['merchant_name'] ?? 'Unknown Merchant';
      final double price =
          (parsedData['total_amount'] as num?)?.toDouble() ?? 0.0;

      DateTime detectedDate = DateTime.now();
      if (parsedData['date'] != null &&
          parsedData['date'].toString().isNotEmpty) {
        detectedDate =
            DateTime.tryParse(parsedData['date'].toString()) ?? DateTime.now();
      }

      final String aiCategoryName = (parsedData['category'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      final matchedCategory = AppCategories.expenseCategories.firstWhere((cat) {
        final String appCatName = cat.name.trim().toLowerCase();
        return appCatName == aiCategoryName ||
            appCatName.contains(aiCategoryName) ||
            aiCategoryName.contains(appCatName);
      }, orElse: () => AppCategories.expenseCategories.last);

      return ResepItem(
        title: title,
        price: price,
        category: matchedCategory,
        dateTime: detectedDate,
      );
    } catch (e) {
      throw Exception("Failed to parse receipt data from voice note.");
    }
  }
}
