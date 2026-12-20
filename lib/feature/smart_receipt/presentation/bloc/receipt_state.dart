import 'package:equatable/equatable.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

sealed class ReceiptState extends Equatable {
  const ReceiptState();

  @override
  List<Object?> get props => [];
}

final class ReceiptInitial extends ReceiptState {
  const ReceiptInitial();
}

final class ReceiptLoading extends ReceiptState {
  const ReceiptLoading();
}

/// Result of an add, update or delete. On failure, [failure] says why.
final class ReceiptOperationState extends ReceiptState {
  final String message;
  final Failure? failure;

  const ReceiptOperationState.success(this.message) : failure = null;
  const ReceiptOperationState.failure(Failure this.failure) : message = '';

  bool get isSuccess => failure == null;

  @override
  List<Object?> get props => [message, failure];
}

final class ReceiptLoaded extends ReceiptState {
  final List<ResepItem> receipts;
  const ReceiptLoaded(this.receipts);

  @override
  List<Object?> get props => [receipts];
}

final class SingleReceiptLoaded extends ReceiptState {
  final ResepItem receipt;
  const SingleReceiptLoaded(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

/// Loading receipts, one receipt or the summary failed.
final class ReceiptError extends ReceiptState {
  final Failure failure;
  const ReceiptError(this.failure);

  @override
  List<Object?> get props => [failure];
}

final class HomeSummaryLoaded extends ReceiptState {
  final ExpenseSummary summary;
  final String userName;
  const HomeSummaryLoaded(this.summary, {required this.userName});

  @override
  List<Object?> get props => [summary, userName];
}
