class ExpenseSummary {
  final double totalSpentThisMonth;
  final double previousMonthSpent;
  final double budgetLimit;
  final String currentMonthName;

  ExpenseSummary({
    required this.totalSpentThisMonth,
    required this.previousMonthSpent,
    required this.budgetLimit,
    required this.currentMonthName,
  });

  // Percentage % Calc
  double get percentageUsed {
    if (budgetLimit == 0) return 0;
    return ((totalSpentThisMonth / budgetLimit) * 100).clamp(0, 100);
  }

  // Remaining Balance
  double get remainingThisMonth {
    final remaining = budgetLimit - totalSpentThisMonth;
    return remaining < 0 ? 0 : remaining;
  }

  // Comparison with Previous Mont
  double get comparisonPercentage {
    if (previousMonthSpent == 0) return 0;
    return ((totalSpentThisMonth - previousMonthSpent) / previousMonthSpent) *
        100;
  }
}
