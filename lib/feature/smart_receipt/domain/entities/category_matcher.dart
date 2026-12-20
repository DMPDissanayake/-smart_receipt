import 'package:smart_receipt/feature/smart_receipt/domain/entities/category.dart';

/// Matches free text (usually an AI answer) to one of [categories].
///
/// 1. Normalize: lower case, drop quotes, turn "and" into "&", tidy the
///    spaces around "&" and "/", strip trailing punctuation.
/// 2. Exact match on the normalized name.
/// 3. Same parts in any order ("Food & Dining" = "Dining & Food").
/// 4. Every part is a known alias of the same category ("Fuel",
///    "Groceries", "Medical").
/// Anything else returns [fallback].
class CategoryMatcher {
  final List<Category> categories;
  final Category fallback;

  /// Single words that identify a category, keyed by category name.
  final Map<String, Set<String>> aliases;

  const CategoryMatcher({
    required this.categories,
    required this.fallback,
    this.aliases = const {},
  });

  Category match(String? text) {
    final wanted = normalize(text);
    if (wanted.isEmpty) return fallback;

    for (final category in categories) {
      if (normalize(category.name) == wanted) return category;
    }

    final wantedParts = _parts(wanted);
    for (final category in categories) {
      final parts = _parts(normalize(category.name));
      if (parts.length == wantedParts.length &&
          parts.containsAll(wantedParts)) {
        return category;
      }
    }

    Category? aliasMatch;
    for (final part in wantedParts) {
      final category = _categoryForAlias(part);
      if (category == null || (aliasMatch != null && aliasMatch != category)) {
        return fallback;
      }
      aliasMatch = category;
    }
    return aliasMatch ?? fallback;
  }

  Category? _categoryForAlias(String word) {
    for (final category in categories) {
      final names = {
        ..._parts(normalize(category.name)),
        ...?aliases[category.name],
      };
      if (names.contains(word)) return category;
    }
    return null;
  }

  static final RegExp _quotes = RegExp('["\'`\u201C\u201D\u2018\u2019]');
  static final RegExp _and = RegExp(r'\band\b');
  static final RegExp _separators = RegExp(r'\s*([&/])\s*');
  static final RegExp _edgePunctuation = RegExp(r'^[\s.,;:!?]+|[\s.,;:!?]+$');
  static final RegExp _spaces = RegExp(r'\s+');

  /// Lower-cased, quote-free text with " & " and " / " separators.
  static String normalize(String? text) => (text ?? '')
      .toLowerCase()
      .replaceAll(_quotes, '')
      .replaceAll(_and, '&')
      .replaceAllMapped(_separators, (m) => ' ${m[1]} ')
      .replaceAll(_edgePunctuation, '')
      .replaceAll(_spaces, ' ')
      .trim();

  static Set<String> _parts(String normalized) => normalized
      .split(RegExp(r'\s*[&/]\s*'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toSet();
}
