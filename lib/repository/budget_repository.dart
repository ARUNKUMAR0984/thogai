import 'package:hive/hive.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';

class BudgetRepository {
  final Box<BudgetModel> _budgetBox = Hive.box<BudgetModel>('budget');
  final Box<TransactionModel> _transactionBox =
      Hive.box<TransactionModel>('transactions');

  // Get current budget
  BudgetModel? getBudget() {
    return _budgetBox.get('current_budget');
  }

  // Set or update budget
  Future<void> setBudget(double monthlyGoal) async {
    final budget = BudgetModel(
      monthlyGoal: monthlyGoal,
      lastUpdated: DateTime.now(),
    );
    await _budgetBox.put('current_budget', budget);
  }

  // Get total expenses for current month
  double getCurrentMonthExpenses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return _transactionBox.values
        .where((tx) =>
            tx.isExpense &&
            tx.date.isAfter(startOfMonth.subtract(Duration(seconds: 1))) &&
            tx.date.isBefore(endOfMonth.add(Duration(seconds: 1))))
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  // Get remaining budget
  double getRemainingBudget() {
    final budget = getBudget();
    if (budget == null) return 0.0;
    
    final expenses = getCurrentMonthExpenses();
    return budget.monthlyGoal - expenses;
  }

  // Get budget percentage used
  double getBudgetPercentage() {
    final budget = getBudget();
    if (budget == null || budget.monthlyGoal == 0) return 0.0;
    
    final expenses = getCurrentMonthExpenses();
    final percentage = (expenses / budget.monthlyGoal) * 100;
    return percentage.clamp(0.0, 100.0);
  }

  // Check if close to budget limit (80% or more)
  bool isCloseToLimit() {
    return getBudgetPercentage() >= 80.0;
  }
}