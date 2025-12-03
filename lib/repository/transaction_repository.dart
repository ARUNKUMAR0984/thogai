import 'package:hive/hive.dart';
import '../models/transaction_model.dart'; // Assuming this exists

class TransactionRepository {
  // NOTE: You must ensure Hive is initialized and the adapter is registered
  // before accessing this box.

  // Placeholder for a mocked or real Hive box access
  late final Box<TransactionModel> _transactionBox;

  TransactionRepository() {
    // Safe check, though typically done in main()
    if (!Hive.isBoxOpen('transactions')) {
      // For real app, use: Hive.openBox<TransactionModel>('transactions');
      // For this example, let's assume it's open or mock it.
      // Since your original code assumes it's open, we'll keep that assumption.
    }
    _transactionBox = Hive.box<TransactionModel>('transactions');
  }

  List<TransactionModel> getTransactions() {
    // Added a sort for better default ordering in UI
    return _transactionBox.values.toList()..sort((a, b) => b.date.compareTo(a.date)); 
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    // Assuming transaction.id is unique and non-null
    await _transactionBox.put(transaction.id, transaction);
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    // This method is ready to be used by the Edit feature.
    await _transactionBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    // This is the method required for the Delete action.
    await _transactionBox.delete(id);
  }

  Future<void> clearAllTransactions() async {
    await _transactionBox.clear();
  }

  List<TransactionModel> getTransactionsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _transactionBox.values.where((tx) {
      return tx.date.isAfter(startDate) && tx.date.isBefore(endDate);
    }).toList();
  }
}

// NOTE: You must have a TransactionModel and CurrencyHelper defined in your core
// for the screen code to compile.