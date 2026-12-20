import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/add_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/delete_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_all_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_monthly_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_receipt_by_id.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/update_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/watch_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';

/// Saved receipts and the home summary. Every handler goes through a use case
/// and turns its [Result] into a state with `fold`; nothing here catches.
class ReceiptBloc extends Bloc<ReceiptEvent, ReceiptState> {
  final GetAllReceipts _getAllReceipts;
  final WatchReceipts _watchReceipts;
  final AddReceipt _addReceipt;
  final UpdateReceipt _updateReceipt;
  final DeleteReceipt _deleteReceipt;
  final GetReceiptById _getReceiptById;
  final GetMonthlySummary _getMonthlySummary;
  final GetUserSettings _getUserSettings;

  ReceiptBloc({
    required GetAllReceipts getAllReceipts,
    required WatchReceipts watchReceipts,
    required AddReceipt addReceipt,
    required UpdateReceipt updateReceipt,
    required DeleteReceipt deleteReceipt,
    required GetReceiptById getReceiptById,
    required GetMonthlySummary getMonthlySummary,
    required GetUserSettings getUserSettings,
  }) : _getAllReceipts = getAllReceipts,
       _watchReceipts = watchReceipts,
       _addReceipt = addReceipt,
       _updateReceipt = updateReceipt,
       _deleteReceipt = deleteReceipt,
       _getReceiptById = getReceiptById,
       _getMonthlySummary = getMonthlySummary,
       _getUserSettings = getUserSettings,
       super(const ReceiptInitial()) {
    on<LoadReceiptsEvent>(_onLoadReceipts);
    on<WatchReceiptsEvent>(_onWatchReceipts, transformer: restartable());
    on<AddReceiptEvent>(
      (event, emit) => _write(
        emit,
        _addReceipt(event.receipt),
        'Receipt added successfully!',
      ),
    );
    on<UpdateReceiptEvent>(
      (event, emit) => _write(
        emit,
        _updateReceipt(event.receipt),
        'Receipt updated successfully!',
      ),
    );
    on<DeleteReceiptEvent>(
      (event, emit) => _write(
        emit,
        _deleteReceipt(event.id),
        'Receipt deleted successfully!',
      ),
    );
    on<GetReceiptByIdEvent>(_onGetReceiptById);
    on<LoadHomeSummaryEvent>(_onLoadHomeSummary);
  }

  Future<void> _onLoadReceipts(
    LoadReceiptsEvent event,
    Emitter<ReceiptState> emit,
  ) async {
    emit(const ReceiptLoading());
    await _emitReceipts(emit);
  }

  /// Number of live subscriptions; while there is one, writes do not
  /// reload (the snapshot already brings the change).
  int _activeWatches = 0;

  Future<void> _onWatchReceipts(
    WatchReceiptsEvent event,
    Emitter<ReceiptState> emit,
  ) async {
    emit(const ReceiptLoading());
    final settingsResult = await _getUserSettings(const NoParams());
    final settings = settingsResult.getOrNull();
    if (settings == null) {
      emit(ReceiptError(settingsResult.failureOrNull()!));
      return;
    }
    _activeWatches++;
    try {
      await emit.onEach<Result<List<ResepItem>>>(
        _watchReceipts(),
        onData: (result) => result.fold(
          onSuccess: (receipts) {
            emit(ReceiptLoaded(receipts));
            emit(
              HomeSummaryLoaded(
                _getMonthlySummary.summarize(receipts, settings.monthlyBudget),
                userName: settings.userName,
              ),
            );
          },
          onFailure: (failure) => emit(ReceiptError(failure)),
        ),
      );
    } finally {
      _activeWatches--;
    }
  }

  Future<void> _onGetReceiptById(
    GetReceiptByIdEvent event,
    Emitter<ReceiptState> emit,
  ) async {
    emit(const ReceiptLoading());
    final result = await _getReceiptById(event.id);
    emit(
      result.fold(
        onSuccess: SingleReceiptLoaded.new,
        onFailure: ReceiptError.new,
      ),
    );
  }

  Future<void> _onLoadHomeSummary(
    LoadHomeSummaryEvent event,
    Emitter<ReceiptState> emit,
  ) async {
    emit(const ReceiptLoading());
    await _emitSummary(emit);
  }

  /// Runs an add, update or delete and reports the outcome. Without a live
  /// subscription it then reloads the receipts and the summary, so screens
  /// never need to ask again; with one, the snapshot brings the change.
  Future<void> _write(
    Emitter<ReceiptState> emit,
    Future<Result<void>> operation,
    String successMessage,
  ) async {
    final result = await operation;
    final succeeded = result.fold(
      onSuccess: (_) {
        emit(ReceiptOperationState.success(successMessage));
        return true;
      },
      onFailure: (failure) {
        emit(ReceiptOperationState.failure(failure));
        return false;
      },
    );
    if (succeeded && _activeWatches == 0) {
      await _emitReceipts(emit);
      await _emitSummary(emit);
    }
  }

  Future<void> _emitReceipts(Emitter<ReceiptState> emit) async {
    final result = await _getAllReceipts(const NoParams());
    emit(
      result.fold(onSuccess: ReceiptLoaded.new, onFailure: ReceiptError.new),
    );
  }

  Future<void> _emitSummary(Emitter<ReceiptState> emit) async {
    final settings = await _getUserSettings(const NoParams());
    final summary = await _getMonthlySummary(const NoParams());
    emit(
      summary.fold(
        onSuccess: (value) => HomeSummaryLoaded(
          value,
          userName: settings.getOrNull()?.userName ?? '',
        ),
        onFailure: ReceiptError.new,
      ),
    );
  }
}
