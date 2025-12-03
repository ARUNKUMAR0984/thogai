import 'package:equatable/equatable.dart';

abstract class BudgetEvent extends Equatable {
  const BudgetEvent();
  @override
  List<Object> get props => [];
}

class LoadBudget extends BudgetEvent {}

class UpdateBudgetGoal extends BudgetEvent {
  final double newGoal;
  const UpdateBudgetGoal(this.newGoal);
  @override
  List<Object> get props => [newGoal];
}

class RefreshBudget extends BudgetEvent {}

class UpdateExpectedPercentage extends BudgetEvent {
  final double newPercentage;
  const UpdateExpectedPercentage(this.newPercentage);
  @override
  List<Object> get props => [newPercentage];
}