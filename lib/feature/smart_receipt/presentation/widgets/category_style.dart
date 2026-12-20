import 'package:flutter/material.dart';
import 'package:smart_receipt/core/ui/category_icons.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';

/// Flutter look of a pure-Dart [Category].
extension CategoryStyle on Category {
  IconData get icon => CategoryIcons.forKey(iconKey);
  Color get color => Color(colorValue);
}
