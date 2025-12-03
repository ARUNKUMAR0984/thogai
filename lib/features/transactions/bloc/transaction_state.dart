class AddTransactionState {
  final String amount;
  final bool isExpense;
  final String category;
  final String notes;
  final DateTime date;
  final bool isLoading;
  final bool isSaved;
  final String? errorMessage;

  AddTransactionState({
    this.amount = '0', // Changed default to '0' for cleaner input logic
    this.isExpense = true,
    this.category = 'Shopping', // Default to an Expense category
    this.notes = '',
    DateTime? date,
    this.isLoading = false,
    this.isSaved = false,
    this.errorMessage,
  }) : date = date ?? DateTime.now();

  AddTransactionState copyWith({
    String? amount,
    bool? isExpense,
    String? category,
    String? notes,
    DateTime? date,
    bool? isLoading,
    bool? isSaved,
    String? errorMessage,
  }) {
    return AddTransactionState(
      amount: amount ?? this.amount,
      isExpense: isExpense ?? this.isExpense,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      isLoading: isLoading ?? this.isLoading,
      isSaved: isSaved ?? this.isSaved,
      errorMessage: errorMessage,
    );
  }
}