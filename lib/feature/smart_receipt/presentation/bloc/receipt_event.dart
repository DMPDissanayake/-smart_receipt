import 'package:equatable/equatable.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

sealed class ReceiptEvent extends Equatable {
  const ReceiptEvent();

  @override
  List<Object?> get props => [];
}

final class LoadReceiptsEvent extends ReceiptEvent {
  const LoadReceiptsEvent();
}

final class AddReceiptEvent extends ReceiptEvent {
  final ResepItem receipt;
  const AddReceiptEvent(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

/// Start (or restart) listening to the receipts; every change, from this
/// device or another, updates the list and the summary.
final class WatchReceiptsEvent extends ReceiptEvent {
  const WatchReceiptsEvent();
}

final class GetReceiptByIdEvent extends ReceiptEvent {
  final String id;
  const GetReceiptByIdEvent(this.id);

  @override
  List<Object?> get props => [id];
}

final class UpdateReceiptEvent extends ReceiptEvent {
  final ResepItem receipt;
  const UpdateReceiptEvent(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

final class DeleteReceiptEvent extends ReceiptEvent {
  final String id;
  const DeleteReceiptEvent(this.id);

  @override
  List<Object?> get props => [id];
}

final class LoadHomeSummaryEvent extends ReceiptEvent {
  const LoadHomeSummaryEvent();
}
