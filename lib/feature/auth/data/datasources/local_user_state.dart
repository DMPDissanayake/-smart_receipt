/// Everything the app keeps on this device for the signed-in user.
abstract interface class LocalUserState {
  /// Removes it. Runs every step even if one fails, then throws the first
  /// error, so one broken step never leaves the others behind.
  Future<void> clear({required String uid});
}

/// Runs a list of clearing steps, registered by each feature in core/di.
class CompositeLocalUserState implements LocalUserState {
  final List<Future<void> Function(String uid)> _steps;
  const CompositeLocalUserState(this._steps);

  @override
  Future<void> clear({required String uid}) async {
    Object? firstError;
    StackTrace? firstStack;
    for (final step in _steps) {
      try {
        await step(uid);
      } on Object catch (error, stackTrace) {
        firstError ??= error;
        firstStack ??= stackTrace;
      }
    }
    if (firstError != null) Error.throwWithStackTrace(firstError, firstStack!);
  }
}
