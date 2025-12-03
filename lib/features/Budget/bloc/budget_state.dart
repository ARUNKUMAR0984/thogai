import 'package:equatable/equatable.dart';

abstract class BudgetState extends Equatable {
  const BudgetState();
  @override
  List<Object> get props => [];
}

class BudgetInitial extends BudgetState {}

class BudgetLoading extends BudgetState {}

class BudgetLoaded extends BudgetState {
  final double monthlyGoal;
  final double spent;
  final double remaining;
  final double percentage;
  final bool isCloseToLimit;
  // This field is managed via PreferencesHelper
  final double expectedPercentage;

  const BudgetLoaded({
    required this.monthlyGoal,
    required this.spent,
    required this.remaining,
    required this.percentage,
    required this.isCloseToLimit,
    required this.expectedPercentage,
  });

  @override
  List<Object> get props => [
        monthlyGoal,
        spent,
        remaining,
        percentage,
        isCloseToLimit,
        expectedPercentage,
      ];

  BudgetLoaded copyWith({
    double? monthlyGoal,
    double? spent,
    double? remaining,
    double? percentage,
    bool? isCloseToLimit,
    double? expectedPercentage,
  }) {
    return BudgetLoaded(
      monthlyGoal: monthlyGoal ?? this.monthlyGoal,
      spent: spent ?? this.spent,
      remaining: remaining ?? this.remaining,
      percentage: percentage ?? this.percentage,
      isCloseToLimit: isCloseToLimit ?? this.isCloseToLimit,
      expectedPercentage: expectedPercentage ?? this.expectedPercentage,
    );
  }
}

class BudgetError extends BudgetState {
  final String message;
  const BudgetError(this.message);
  @override
  List<Object> get props => [message];
}