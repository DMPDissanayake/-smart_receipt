/// Firestore collection names. firestore.rules uses the same paths.
abstract final class FirestorePaths {
  static const String users = 'users';
  static const String receipts = 'receipts';

  /// Firestore allows at most 500 writes per batch; stay well below it.
  static const int maxBatchWrites = 400;
}

/// Splits [items] into lists of at most [size] items, in order.
List<List<T>> chunked<T>(List<T> items, int size) {
  if (size < 1) throw ArgumentError.value(size, 'size', 'must be positive');
  return [
    for (var start = 0; start < items.length; start += size)
      items.sublist(
        start,
        start + size > items.length ? items.length : start + size,
      ),
  ];
}
