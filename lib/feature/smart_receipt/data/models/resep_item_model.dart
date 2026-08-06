import 'package:isar/isar.dart';

part 'resep_item_model.g.dart';

@collection
class ResepItemModel {
  Id id = Isar.autoIncrement;
  late String title;
  late double price;
  late DateTime dateTime;
  String? description;
  bool? isIncome;
  late CategoryModel category;
}

@embedded
class CategoryModel {
  String? name;
  int? iconCodePoint;
  int? colorValue;
  String? description;
}
