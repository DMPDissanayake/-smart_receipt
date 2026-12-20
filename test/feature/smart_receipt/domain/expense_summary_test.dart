import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';

ExpenseSummary summary({
  double spent = 0,
  double previous = 0,
  double budget = 100,
}) => ExpenseSummary(
  totalSpentThisMonth: spent,
  previousMonthSpent: previous,
  budgetLimit: budget,
  currentMonthName: 'December',
);

void main() {
  test('percentageUsed is clamped to 0..100 and 0 without a budget', () {
    expect(summary(spent: 25).percentageUsed, 25);
    expect(summary(spent: 250).percentageUsed, 100);
    expect(summary(spent: 25, budget: 0).percentageUsed, 0);
  });

  test('remainingThisMonth never goes below 0', () {
    expect(summary(spent: 30).remainingThisMonth, 70);
    expect(summary(spent: 130).remainingThisMonth, 0);
  });

  test('comparisonPercentage compares with last month', () {
    expect(summary(spent: 150, previous: 100).comparisonPercentage, 50);
    expect(summary(spent: 50, previous: 100).comparisonPercentage, -50);
    expect(summary(spent: 50).comparisonPercentage, 0);
  });
}
