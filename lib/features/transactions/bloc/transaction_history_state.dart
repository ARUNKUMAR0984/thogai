import 'package:equatable/equatable.dart';
import '../../../models/transaction_model.dart'; // Assuming this exists

class TransactionHistoryState extends Equatable {
  final bool isLoading;
  final List<TransactionModel> transactions;
  final List<TransactionModel> filteredTransactions;
  final Map<String, List<TransactionModel>> groupedTransactions;
  final String? selectedCategory;
  final String? selectedType;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? searchQuery; // Added to persist the search query

  const TransactionHistoryState({
    required this.isLoading,
    required this.transactions,
    required this.filteredTransactions,
    required this.groupedTransactions,
    this.selectedCategory,
    this.selectedType,
    this.startDate,
    this.endDate,
    this.searchQuery,
  });

  factory TransactionHistoryState.initial() {
    return TransactionHistoryState(
      isLoading: true,
      transactions: [],
      filteredTransactions: [],
      groupedTransactions: {},
      searchQuery: '',
    );
  }

  TransactionHistoryState copyWith({
    bool? isLoading,
    List<TransactionModel>? transactions,
    List<TransactionModel>? filteredTransactions,
    Map<String, List<TransactionModel>>? groupedTransactions,
    String? selectedCategory,
    String? selectedType,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) {
    return TransactionHistoryState(
      isLoading: isLoading ?? this.isLoading,
      transactions: transactions ?? this.transactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      groupedTransactions: groupedTransactions ?? this.groupedTransactions,
      selectedCategory: selectedCategory,
      selectedType: selectedType,
      startDate: startDate,
      endDate: endDate,
      searchQuery: searchQuery ?? this.searchQuery, // Use provided query or current one
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        transactions,
        filteredTransactions,
        groupedTransactions,
        selectedCategory,
        selectedType,
        startDate,
        endDate,
        searchQuery,
      ];
}