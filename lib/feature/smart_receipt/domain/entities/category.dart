import 'package:equatable/equatable.dart';

/// A spending or income category.
///
/// Pure Dart: the icon is a stable [iconKey] and the colour is an ARGB
/// [colorValue]. The presentation layer turns both into Flutter types.
class Category extends Equatable {
  final String name;

  /// Stable key of the category's icon, e.g. `groceries`.
  final String iconKey;

  /// Colour as a 32-bit ARGB value, e.g. `0xFFF59E0B`.
  final int colorValue;
  final String description;

  const Category({
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.description,
  });

  @override
  List<Object?> get props => [name, iconKey, colorValue, description];
}
