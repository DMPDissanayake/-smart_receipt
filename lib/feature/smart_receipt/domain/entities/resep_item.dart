import 'package:equatable/equatable.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';

/// One saved expense (or income) entry.
class ResepItem extends Equatable {
  final String title;
  final double price;
  final Category category;
  final DateTime dateTime;
  final String? description;

  /// Firestore document id; null for an entry that is not saved yet.
  final String? id;
  final bool? isIncome;

  const ResepItem({
    required this.title,
    required this.price,
    required this.category,
    required this.dateTime,
    this.description,
    this.id,
    this.isIncome,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    price,
    category,
    dateTime,
    description,
    isIncome,
  ];
}
