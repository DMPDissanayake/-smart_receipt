import 'package:equatable/equatable.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';

abstract class ReceiptEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadReceiptsEvent extends ReceiptEvent {}

class AddReceiptEvent extends ReceiptEvent {
  final ResepItem receipt;
  AddReceiptEvent(this.receipt);
}

class GetReceiptByIdEvent extends ReceiptEvent {
  final int id;
  GetReceiptByIdEvent(this.id);
}

class UpdateReceiptEvent extends ReceiptEvent {
  final ResepItem receipt;
  UpdateReceiptEvent(this.receipt);
}

class DeleteReceiptEvent extends ReceiptEvent {
  final int id;
  DeleteReceiptEvent(this.id);
}

class LoadHomeSummaryEvent extends ReceiptEvent {}
