import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thogai/features/transactions/bloc/transaction_event.dart';
import 'package:thogai/features/transactions/bloc/transaction_state.dart';
import 'package:uuid/uuid.dart';

import '../../../repository/transaction_repository.dart';
import '../../../models/transaction_model.dart';

class AddTransactionBloc extends Bloc<AddTransactionEvent, AddTransactionState> {
  final TransactionRepository repository;

  AddTransactionBloc({required this.repository}) : super(AddTransactionState()) {
    on<InitializeTransaction>(_onInitializeTransaction); 
    on<AmountChanged>(_onAmountChanged);
    on<TypeChanged>(_onTypeChanged);
    on<CategoryChanged>(_onCategoryChanged);
    on<NotesChanged>(_onNotesChanged);
    on<DateChanged>(_onDateChanged);
    on<SaveTransaction>(_onSaveTransaction);
  }

  void _onInitializeTransaction(InitializeTransaction event, Emitter<AddTransactionState> emit) {
    final defaultCategory = event.isExpense ? 'Shopping' : 'Salary';
    emit(state.copyWith(
      isExpense: event.isExpense,
      category: defaultCategory,
    ));
  }

  void _onAmountChanged(AmountChanged event, Emitter<AddTransactionState> emit) {
    emit(state.copyWith(amount: event.amount));
  }

  void _onTypeChanged(TypeChanged event, Emitter<AddTransactionState> emit) {
    final defaultCategory = event.isExpense ? 'Shopping' : 'Salary';
    emit(state.copyWith(isExpense: event.isExpense, category: defaultCategory));
  }

  void _onCategoryChanged(CategoryChanged event, Emitter<AddTransactionState> emit) {
    emit(state.copyWith(category: event.category));
  }

  void _onNotesChanged(NotesChanged event, Emitter<AddTransactionState> emit) {
    emit(state.copyWith(notes: event.notes));
  }

  void _onDateChanged(DateChanged event, Emitter<AddTransactionState> emit) {
    emit(state.copyWith(date: event.date));
  }

  Future<void> _onSaveTransaction(
  SaveTransaction event,
  Emitter<AddTransactionState> emit,
) async {
  final amountValue = double.tryParse(state.amount);

  if (amountValue == null || amountValue <= 0.0) {
    emit(state.copyWith(errorMessage: 'Please enter a valid amount greater than zero.', isLoading: false));
    return;
  }
  if (state.category.isEmpty || state.category == 'Select Category' || state.category == 'General Expense' || state.category == 'General Income') {
    // You might want a stronger validation here depending on your required defaults
    // For now, allow saving even with generic categories.
  }

  emit(state.copyWith(isLoading: true, errorMessage: null));

  try {
    final transaction = TransactionModel(
      id: const Uuid().v4(),
      title: state.notes.isEmpty ? state.category : state.notes, 
      amount: amountValue, 
      date: state.date,
      category: state.category,
      isExpense: state.isExpense,
    );

    await repository.addTransaction(transaction); 

    emit(state.copyWith(isLoading: false, isSaved: true));
  } catch (e) {
    emit(state.copyWith(
      isLoading: false,
      errorMessage: 'Failed to save transaction: $e',
    ));
  }
}
}