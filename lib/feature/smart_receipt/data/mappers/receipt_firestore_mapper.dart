import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

/// Converts receipts to and from `users/{uid}/receipts/{id}` documents.
///
/// Categories are stored by canonical name only and resolved through
/// [AppCategories] on read: icon code points and colours are never stored,
/// so changing an icon never needs a data migration.
abstract final class ReceiptFirestoreMapper {
  static const String title = 'title';
  static const String price = 'price';
  static const String category = 'category';
  static const String dateTime = 'dateTime';
  static const String isIncome = 'isIncome';
  static const String description = 'description';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  /// The built-in category name to store for [value].
  static String canonicalCategoryName(Category value) =>
      AppCategories.resolve(value.name).name;

  /// A new document. [created] fixes `createdAt` (the migration uses the
  /// receipt's own date, so a retried upload writes identical data);
  /// otherwise the server time is used.
  static Map<String, dynamic> toNewDocument(
    ResepItem item, {
    DateTime? created,
  }) => {
    ..._fields(item),
    createdAt: created == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(created),
    updatedAt: FieldValue.serverTimestamp(),
  };

  /// The fields to merge into an existing document; `createdAt` is kept.
  static Map<String, dynamic> toUpdate(ResepItem item) => {
    ..._fields(item),
    updatedAt: FieldValue.serverTimestamp(),
  };

  static Map<String, dynamic> _fields(ResepItem item) => {
    title: item.title,
    price: item.price,
    category: canonicalCategoryName(item.category),
    dateTime: Timestamp.fromDate(item.dateTime),
    isIncome: item.isIncome ?? false,
    description: item.description,
  };

  /// Reads a document, tolerating missing or mistyped fields.
  static ResepItem fromDocument(String id, Map<String, dynamic> data) =>
      ResepItem(
        id: id,
        title: data[title] is String ? data[title] as String : '',
        price: data[price] is num ? (data[price] as num).toDouble() : 0,
        category: AppCategories.resolve(
          data[category] is String ? data[category] as String : null,
        ),
        dateTime: _date(data[dateTime]),
        description: data[description] is String
            ? data[description] as String
            : null,
        isIncome: data[isIncome] == true,
      );

  static DateTime _date(Object? value) => switch (value) {
    final Timestamp timestamp => timestamp.toDate(),
    final DateTime date => date,
    _ => DateTime.fromMillisecondsSinceEpoch(0),
  };
}
