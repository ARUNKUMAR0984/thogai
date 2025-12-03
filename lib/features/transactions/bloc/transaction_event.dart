abstract class AddTransactionEvent {
  const AddTransactionEvent();
}

class InitializeTransaction extends AddTransactionEvent {
  final bool isExpense;
  InitializeTransaction({required this.isExpense});
}

class AmountChanged extends AddTransactionEvent {
  final String amount;
  AmountChanged(this.amount);
}

class TypeChanged extends AddTransactionEvent {
  final bool isExpense;
  TypeChanged(this.isExpense);
}

class CategoryChanged extends AddTransactionEvent {
  final String category;
  CategoryChanged(this.category);
}

class NotesChanged extends AddTransactionEvent {
  final String notes;
  NotesChanged(this.notes);
}

class DateChanged extends AddTransactionEvent {
  final DateTime date;
  DateChanged(this.date);
}

class SaveTransaction extends AddTransactionEvent {}