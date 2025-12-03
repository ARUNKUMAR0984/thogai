import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thogai/core/utils/preference_helper.dart';
import 'package:thogai/features/dashboard/bloc/dashboard_event.dart';
import 'package:thogai/features/dashboard/bloc/dashboard_state.dart';
import '../../../repository/transaction_repository.dart';
import '../../../models/transaction_model.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final TransactionRepository repository;

  DashboardBloc({required this.repository}) : super(DashboardInitial()) {
    on<LoadDashboardData>(_onLoadDashboardData);
    on<RefreshDashboard>(_onRefreshDashboard);
  }

  Future<void> _onLoadDashboardData(
    LoadDashboardData event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    try {
      final userName = await PreferencesHelper.getUserName() ?? "User";
      final allTransactions = repository.getTransactions();
      
      // Sort by date descending (newest first)
      allTransactions.sort((a, b) => b.date.compareTo(a.date));
      
      // Calculate income, expenses, and balance
      final financialData = _calculateFinancials(allTransactions);
      
      // Take first 5 transactions (both income and expenses)
      final recentTransactions = allTransactions.take(5).toList();
      
      print('DEBUG: Total transactions: ${allTransactions.length}');
      print('DEBUG: Total Income: ${financialData['totalIncome']}');
      print('DEBUG: Total Expense: ${financialData['totalExpense']}');
      print('DEBUG: Balance: ${financialData['balance']}');
      print('DEBUG: Recent transactions: ${recentTransactions.length}');

      emit(DashboardLoaded(
        userName: userName,
        totalBalance: financialData['balance']!,
        totalIncome: financialData['totalIncome']!,
        totalExpense: financialData['totalExpense']!,
        recentTransactions: recentTransactions,
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onRefreshDashboard(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final userName = await PreferencesHelper.getUserName() ?? "User";
      final allTransactions = repository.getTransactions();
      
      // Sort by date descending
      allTransactions.sort((a, b) => b.date.compareTo(a.date));
      
      final financialData = _calculateFinancials(allTransactions);

      emit(DashboardLoaded(
        userName: userName,
        totalBalance: financialData['balance']!,
        totalIncome: financialData['totalIncome']!,
        totalExpense: financialData['totalExpense']!,
        recentTransactions: allTransactions.take(5).toList(),
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  /// Calculates total income, total expense, and net balance
  Map<String, double> _calculateFinancials(List<TransactionModel> transactions) {
    double totalIncome = 0;
    double totalExpense = 0;

    for (var tx in transactions) {
      if (tx.isExpense) {
        // For expenses, add the absolute value
        totalExpense += tx.amount.abs();
      } else {
        // For income, add the absolute value
        totalIncome += tx.amount.abs();
      }
    }

    // Balance = Income - Expenses
    final balance = totalIncome - totalExpense;

    return {
      'totalIncome': totalIncome,
      'totalExpense': totalExpense,
      'balance': balance,
    };
  }
}