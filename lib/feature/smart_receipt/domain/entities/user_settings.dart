import 'package:equatable/equatable.dart';

/// User preferences the app reads, such as the monthly budget.
class UserSettings extends Equatable {
  final double monthlyBudget;
  final String userName;

  const UserSettings({required this.monthlyBudget, required this.userName});

  /// Values used until the user can change them in the app.
  static const UserSettings defaults = UserSettings(
    monthlyBudget: 180000.0,
    userName: 'DMP Dissnayake',
  );

  @override
  List<Object?> get props => [monthlyBudget, userName];
}
