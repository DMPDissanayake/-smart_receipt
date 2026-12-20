import 'package:intl/intl.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';

/// This month's spending against the budget, compared with last month.
///
/// Only expenses count (`isIncome` false or null). The budget comes from
/// [SettingsRepository].
class GetMonthlySummary implements UseCase<ExpenseSummary, NoParams> {
  final ReceiptRepository _receipts;
  final SettingsRepository _settings;
  final DateTime Function() _clock;

  GetMonthlySummary(
    this._receipts,
    this._settings, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  @override
  Future<Result<ExpenseSummary>> call(NoParams params) async {
    final receiptsResult = await _receipts.getAllReceipts();
    final settingsResult = await _settings.getSettings();
    return switch ((receiptsResult, settingsResult)) {
      (Success(value: final receipts), Success(value: final settings)) =>
        Success(summarize(receipts, settings.monthlyBudget)),
      (Err(:final failure), _) || (_, Err(:final failure)) => Err(failure),
    };
  }

  /// The summary for receipts already loaded (e.g. from a live snapshot),
  /// without reading the repository again.
  ExpenseSummary summarize(List<ResepItem> receipts, double budget) {
    final now = _clock();
    final previousMonth = DateTime(now.year, now.month - 1);
    return ExpenseSummary(
      totalSpentThisMonth: _spentIn(receipts, now),
      previousMonthSpent: _spentIn(receipts, previousMonth),
      budgetLimit: budget,
      currentMonthName: DateFormat('MMMM').format(now),
    );
  }

  static double _spentIn(List<ResepItem> receipts, DateTime month) => receipts
      .where(
        (item) =>
            item.dateTime.year == month.year &&
            item.dateTime.month == month.month &&
            item.isIncome != true,
      )
      .fold(0.0, (sum, item) => sum + item.price);
}
