import 'package:equatable/equatable.dart';

/// Spending for the current month compared with the budget and last month.
class ExpenseSummary extends Equatable {
  final double totalSpentThisMonth;
  final double previousMonthSpent;
  final double budgetLimit;
  final String currentMonthName;

  const ExpenseSummary({
    required this.totalSpentThisMonth,
    required this.previousMonthSpent,
    required this.budgetLimit,
    required this.currentMonthName,
  });

  /// Share of the budget used, from 0 to 100.
  double get percentageUsed {
    if (budgetLimit == 0) return 0;
    return ((totalSpentThisMonth / budgetLimit) * 100).clamp(0, 100);
  }

  /// Budget left this month, never below 0.
  double get remainingThisMonth {
    final remaining = budgetLimit - totalSpentThisMonth;
    return remaining < 0 ? 0 : remaining;
  }

  /// Change against last month, in percent. 0 when last month had no spending.
  double get comparisonPercentage {
    if (previousMonthSpent == 0) return 0;
    return ((totalSpentThisMonth - previousMonthSpent) / previousMonthSpent) *
        100;
  }

  @override
  List<Object?> get props => [
    totalSpentThisMonth,
    previousMonthSpent,
    budgetLimit,
    currentMonthName,
  ];
}
