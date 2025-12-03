import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../repository/transaction_repository.dart'; // Assuming this exists
import '../../../models/transaction_model.dart'; // Assuming this exists
import 'transaction_history_event.dart';
import 'transaction_history_state.dart';

class TransactionHistoryBloc extends Bloc<TransactionHistoryEvent, TransactionHistoryState> {
  final TransactionRepository repository;

  TransactionHistoryBloc({required this.repository}) : super(TransactionHistoryState.initial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<SearchTransactions>(_onSearchTransactions);
    on<FilterByCategory>(_onFilterByCategory);
    on<FilterByType>(_onFilterByType);
    on<FilterByDate>(_onFilterByDate);
    on<ClearFilters>(_onClearFilters);
    on<ClearAllTransactions>(_onClearAllTransactions);
    on<DeleteTransaction>(_onDeleteTransaction); // NEW Handler
  }

  List<TransactionModel> allTransactions = [];

  void _onLoadTransactions(
      LoadTransactions event, Emitter<TransactionHistoryState> emit) async {
    // Note: Made this async to simulate a real load
    allTransactions = repository.getTransactions(); 
    _applyFilters(emit, newSearchQuery: state.searchQuery); // Re-apply current filters if any
    
    // We already emit inside _applyFilters, so no need for a final emit here unless loading state needs to be managed separately
    if (state.isLoading) {
      emit(state.copyWith(isLoading: false));
    }
  }

  void _onSearchTransactions(
      SearchTransactions event, Emitter<TransactionHistoryState> emit) {
    emit(state.copyWith(searchQuery: event.query)); // Save the query to state
    _applyFilters(emit);
  }

  void _onFilterByCategory(
      FilterByCategory event, Emitter<TransactionHistoryState> emit) {
    emit(state.copyWith(selectedCategory: event.category));
    _applyFilters(emit);
  }

  void _onFilterByType(
      FilterByType event, Emitter<TransactionHistoryState> emit) {
    emit(state.copyWith(selectedType: event.type));
    _applyFilters(emit);
  }

  void _onFilterByDate(
      FilterByDate event, Emitter<TransactionHistoryState> emit) {
    emit(state.copyWith(startDate: event.startDate, endDate: event.endDate));
    _applyFilters(emit);
  }

  void _onClearFilters(
      ClearFilters event, Emitter<TransactionHistoryState> emit) {
    emit(state.copyWith(
      selectedCategory: null,
      selectedType: null,
      startDate: null,
      endDate: null,
      searchQuery: '', // Also clear search query
    ));
    _applyFilters(emit); // Apply filters with null/empty values
  }

  void _onClearAllTransactions(
      ClearAllTransactions event, Emitter<TransactionHistoryState> emit) async {
    await repository.clearAllTransactions();
    allTransactions.clear();

    emit(state.copyWith(
      transactions: [],
      filteredTransactions: [],
      groupedTransactions: {},
      selectedCategory: null,
      selectedType: null,
      startDate: null,
      endDate: null,
      searchQuery: '',
    ));
  }

  // NEW: Handler for deleting a single transaction
  void _onDeleteTransaction(
      DeleteTransaction event, Emitter<TransactionHistoryState> emit) async {
    await repository.deleteTransaction(event.id);
    
    // 1. Remove from master list
    allTransactions.removeWhere((tx) => tx.id == event.id);
    
    // 2. Re-apply all current filters to update the UI
    _applyFilters(emit);
  }

  void _applyFilters(Emitter<TransactionHistoryState> emit, {String? newSearchQuery}) {
    List<TransactionModel> filtered = allTransactions;
    final currentSearchQuery = newSearchQuery ?? state.searchQuery ?? '';

    // 1. Filter by Search Query
    if (currentSearchQuery.isNotEmpty) {
      final query = currentSearchQuery.toLowerCase();
      filtered = filtered.where((tx) {
        return tx.title.toLowerCase().contains(query) ||
            tx.category.toLowerCase().contains(query);
      }).toList();
    }

    // 2. Filter by Category
    if (state.selectedCategory != null) {
      filtered = filtered
          .where((tx) =>
              tx.category.toLowerCase() == state.selectedCategory!.toLowerCase())
          .toList();
    }

    // 3. Filter by Type (income/expense)
    if (state.selectedType != null) {
      if (state.selectedType == 'income') {
        filtered = filtered.where((tx) => !tx.isExpense).toList();
      } else if (state.selectedType == 'expense') {
        filtered = filtered.where((tx) => tx.isExpense).toList();
      }
    }

    // 4. Filter by Date
    if (state.startDate != null && state.endDate != null) {
      filtered = filtered.where((tx) {
        // Filter is inclusive of start date and end date
        final start = DateTime(state.startDate!.year, state.startDate!.month, state.startDate!.day);
        final end = DateTime(state.endDate!.year, state.endDate!.month, state.endDate!.day, 23, 59, 59);
        return tx.date.isAfter(start.subtract(const Duration(milliseconds: 1))) &&
            tx.date.isBefore(end.add(const Duration(milliseconds: 1)));
      }).toList();
    }

    emit(state.copyWith(
      filteredTransactions: filtered,
      groupedTransactions: _groupTransactions(filtered),
      // Only update searchQuery here if it was provided as newSearchQuery
      searchQuery: newSearchQuery, 
    ));
  }

  Map<String, List<TransactionModel>> _groupTransactions(
      List<TransactionModel> transactions) {
    final Map<String, List<TransactionModel>> grouped = {};

    // Sort transactions by date (descending) before grouping
    transactions.sort((a, b) => b.date.compareTo(a.date));

    for (var tx in transactions) {
      final dateKey = DateFormat('dd MMM yyyy').format(tx.date);
      if (grouped.containsKey(dateKey)) {
        grouped[dateKey]!.add(tx);
      } else {
        grouped[dateKey] = [tx];
      }
    }
    return grouped;
  }
}