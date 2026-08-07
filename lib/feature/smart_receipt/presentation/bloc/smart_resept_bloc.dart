import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/smart_receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_state.dart';

class ReceiptBloc extends Bloc<ReceiptEvent, ReceiptState> {
  final ReceiptRepository repository;

  ReceiptBloc(this.repository) : super(ReceiptInitial()) {
    // Fetch All
    on<LoadReceiptsEvent>((event, emit) async {
      emit(ReceiptLoading());
      try {
        final receipts = await repository.getAllReceipts();
        emit(ReceiptLoaded(receipts));
      } catch (e) {
        emit(ReceiptError(e.toString()));
      }
    });

    // Add Item
    on<AddReceiptEvent>((event, emit) async {
      try {
        await repository.addReceipt(event.receipt);
        emit(
          ReceiptOperationState(
            isSuccess: true,
            message: "Receipt added successfully!",
          ),
        );
        final receipts = await repository.getAllReceipts();
        emit(ReceiptLoaded(receipts));
      } catch (e) {
        emit(ReceiptOperationState(isSuccess: false, message: e.toString()));
      }
    });

    // Get Item by ID
    on<GetReceiptByIdEvent>((event, emit) async {
      emit(ReceiptLoading());
      try {
        final receipt = await repository.getReceiptById(event.id);
        if (receipt != null) {
          emit(SingleReceiptLoaded(receipt));
        } else {
          emit(ReceiptError("Item not found"));
        }
      } catch (e) {
        emit(ReceiptError(e.toString()));
      }
    });

    // Update
    on<UpdateReceiptEvent>((event, emit) async {
      try {
        await repository.updateReceipt(event.receipt);
        emit(
          ReceiptOperationState(
            isSuccess: true,
            message: "Receipt updated successfully!",
          ),
        );
        final receipts = await repository.getAllReceipts();
        emit(ReceiptLoaded(receipts));
      } catch (e) {
        emit(
          ReceiptOperationState(
            isSuccess: false,
            message: "Failed to update receipt: $e",
          ),
        );
      }
    });

    // Delete
    on<DeleteReceiptEvent>((event, emit) async {
      try {
        await repository.deleteReceipt(event.id);
        emit(
          ReceiptOperationState(
            isSuccess: true,
            message: "Receipt deleted successfully!",
          ),
        );
        final receipts = await repository.getAllReceipts();
        emit(ReceiptLoaded(receipts));
      } catch (e) {
        emit(
          ReceiptOperationState(
            isSuccess: false,
            message: "Failed to delete receipt: $e",
          ),
        );
      }
    });

    on<LoadHomeSummaryEvent>((event, emit) async {
      emit(ReceiptLoading());
      try {
        final allReceipts = await repository.getAllReceipts();
        final now = DateTime.now();
        final currentMonthItems = allReceipts
            .where(
              (item) =>
                  item.dateTime.month == now.month &&
                  item.dateTime.year == now.year &&
                  (item.isIncome == false || item.isIncome == null),
            )
            .toList();
        final previousMonth = DateTime(now.year, now.month - 1);
        final previousMonthItems = allReceipts
            .where(
              (item) =>
                  item.dateTime.month == previousMonth.month &&
                  item.dateTime.year == previousMonth.year &&
                  (item.isIncome == false || item.isIncome == null),
            )
            .toList();
        final totalSpentThisMonth = currentMonthItems.fold<double>(
          0.0,
          (sum, item) => sum + item.price,
        );
        final previousMonthSpent = previousMonthItems.fold<double>(
          0.0,
          (sum, item) => sum + item.price,
        );
        const double budgetLimit = 180000.0;
        final summary = ExpenseSummary(
          totalSpentThisMonth: totalSpentThisMonth,
          previousMonthSpent: previousMonthSpent,
          budgetLimit: budgetLimit,
          currentMonthName: DateFormat('MMMM').format(now),
        );
        emit(HomeSummaryLoaded(summary));
      } catch (e) {
        emit(ReceiptError(e.toString()));
      }
    });
  }
}
