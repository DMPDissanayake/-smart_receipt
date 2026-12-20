import 'package:smart_receipt/core/error/error_mapper.dart';
import 'package:smart_receipt/core/result/result.dart';

/// For repository implementations only: runs a data-source call and turns
/// any exception into an [Err] through [mapErrorToFailure].
///
/// This is the one try/catch that converts exceptions to failures.
mixin RepositoryGuard {
  Future<Result<T>> guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Object catch (error, stackTrace) {
      return Err(mapErrorToFailure(error, stackTrace));
    }
  }
}
