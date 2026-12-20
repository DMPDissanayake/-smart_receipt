import 'package:equatable/equatable.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

abstract class ReceiptState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ReceiptInitial extends ReceiptState {}

class ReceiptLoading extends ReceiptState {}

class ReceiptOperationState extends ReceiptState {
  final bool isSuccess;
  final String message;

  ReceiptOperationState({required this.isSuccess, required this.message});

  @override
  List<Object?> get props => [isSuccess, message];
}

class ReceiptLoaded extends ReceiptState {
  final List<ResepItem> receipts;
  ReceiptLoaded(this.receipts);

  @override
  List<Object?> get props => [receipts];
}

class SingleReceiptLoaded extends ReceiptState {
  final ResepItem receipt;
  SingleReceiptLoaded(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

class ReceiptError extends ReceiptState {
  final String message;
  ReceiptError(this.message);
}

class HomeSummaryLoaded extends ReceiptState {
  final ExpenseSummary summary;
  HomeSummaryLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}
