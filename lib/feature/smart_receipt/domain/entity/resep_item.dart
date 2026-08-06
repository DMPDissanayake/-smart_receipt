import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';

class ResepItem {
  final String title;
  final double price;
  final Category category;
  final DateTime dateTime;
  final String? description;
  final int? id;
  final bool? isIncome;

  ResepItem({
    required this.title,
    required this.price,
    required this.category,
    required this.dateTime,
    this.description,
    this.id,
    this.isIncome,
  });
}
