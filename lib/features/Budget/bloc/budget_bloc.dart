import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thogai/core/utils/preference_helper.dart';
import 'package:thogai/features/Budget/bloc/budget_event.dart';
import 'package:thogai/features/Budget/bloc/budget_state.dart';
import 'package:thogai/repository/budget_repository.dart';
 // 💡 Using PreferencesHelper


class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final BudgetRepository budgetRepository;
  
  BudgetBloc({required this.budgetRepository}) : super(BudgetInitial()) {
    on<LoadBudget>(_onLoadBudget);
    on<UpdateBudgetGoal>(_onUpdateBudgetGoal);
    on<RefreshBudget>(_onRefreshBudget);
    on<UpdateExpectedPercentage>(_onUpdateExpectedPercentage);
  }

  Future<void> _onLoadBudget(
    LoadBudget event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      emit(BudgetLoading());
      
      final budget = budgetRepository.getBudget();
      final monthlyGoal = budget?.monthlyGoal ?? 1000.0;
      
      if (budget == null) {
        // Assume budgetRepository.setBudget creates a minimal budget model for tracking
        await budgetRepository.setBudget(monthlyGoal);
      }
      
      final spent = budgetRepository.getCurrentMonthExpenses();
      final remaining = budgetRepository.getRemainingBudget();
      final percentage = budgetRepository.getBudgetPercentage();
      final isCloseToLimit = budgetRepository.isCloseToLimit();

      // 🎯 Load expectedPercentage from PreferencesHelper (non-blocking, non-Hive access)
      final expectedPercentage = await PreferencesHelper.getExpectedPercentage();

      emit(BudgetLoaded(
        monthlyGoal: monthlyGoal,
        spent: spent,
        remaining: remaining,
        percentage: percentage,
        isCloseToLimit: isCloseToLimit,
        expectedPercentage: expectedPercentage, // Passed to state
      ));
    } catch (e) {
      emit(BudgetError('Failed to load budget: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateBudgetGoal(
    UpdateBudgetGoal event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      await budgetRepository.setBudget(event.newGoal);
      
      final spent = budgetRepository.getCurrentMonthExpenses();
      final remaining = budgetRepository.getRemainingBudget();
      final percentage = budgetRepository.getBudgetPercentage();
      final isCloseToLimit = budgetRepository.isCloseToLimit();
      
      // Preserve current expected percentage from preferences
      final expectedPercentage = await PreferencesHelper.getExpectedPercentage();

      emit(BudgetLoaded(
        monthlyGoal: event.newGoal,
        spent: spent,
        remaining: remaining,
        percentage: percentage,
        isCloseToLimit: isCloseToLimit,
        expectedPercentage: expectedPercentage, // Preserved
      ));
    } catch (e) {
      emit(BudgetError('Failed to update budget: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshBudget(
    RefreshBudget event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      final budget = budgetRepository.getBudget();
      if (budget == null) {
        emit(BudgetError('No budget found'));
        return;
      }

      final spent = budgetRepository.getCurrentMonthExpenses();
      final remaining = budgetRepository.getRemainingBudget();
      final percentage = budgetRepository.getBudgetPercentage();
      final isCloseToLimit = budgetRepository.isCloseToLimit();
      
      // Load expectedPercentage from PreferencesHelper
      final expectedPercentage = await PreferencesHelper.getExpectedPercentage();

      emit(BudgetLoaded(
        monthlyGoal: budget.monthlyGoal,
        spent: spent,
        remaining: remaining,
        percentage: percentage,
        isCloseToLimit: isCloseToLimit,
        expectedPercentage: expectedPercentage, // Used preferences value
      ));
    } catch (e) {
      emit(BudgetError('Failed to refresh budget: ${e.toString()}'));
    }
  }
  
  // 🎯 HANDLER TO UPDATE USER'S CUSTOM EXPECTED PACE
  Future<void> _onUpdateExpectedPercentage(
    UpdateExpectedPercentage event,
    Emitter<BudgetState> emit,
  ) async {
    if (state is BudgetLoaded) {
      final loadedState = state as BudgetLoaded;
      
      // 1. Persist the new value in SharedPreferences
      await PreferencesHelper.setExpectedPercentage(event.newPercentage);

      // 2. Update the state using copyWith
      emit(loadedState.copyWith(
        expectedPercentage: event.newPercentage,
      ));
    }
  }
}