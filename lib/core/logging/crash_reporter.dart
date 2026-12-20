/// Where serious errors are reported. Plug in Crashlytics or Sentry by
/// implementing this and registering it in core/di.
abstract interface class CrashReporter {
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
    bool fatal = false,
  });
}

/// Reports nothing. The default until a crash reporting service is added.
class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
    bool fatal = false,
  }) async {}
}
