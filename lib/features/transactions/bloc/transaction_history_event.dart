abstract class TransactionHistoryEvent {}

class LoadTransactions extends TransactionHistoryEvent {}

class SearchTransactions extends TransactionHistoryEvent {
  final String query;
  SearchTransactions(this.query);
}

class FilterByDate extends TransactionHistoryEvent {
  final DateTime? startDate;
  final DateTime? endDate;
  FilterByDate({this.startDate, this.endDate});
}

class FilterByCategory extends TransactionHistoryEvent {
  final String? category;
  FilterByCategory(this.category);
}

class FilterByType extends TransactionHistoryEvent {
  final String? type; // 'income', 'expense', or null for all
  FilterByType(this.type);
}

class ClearFilters extends TransactionHistoryEvent {}
class ClearAllTransactions extends TransactionHistoryEvent {}

// NEW: Event to delete a single transaction
class DeleteTransaction extends TransactionHistoryEvent {
  final String id;
  DeleteTransaction(this.id);
}