import 'package:equatable/equatable.dart';
import 'package:smart_receipt/core/result/result.dart';

/// One application action. Use cases never throw: they return a [Result].
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Parameters for a use case that needs none.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
