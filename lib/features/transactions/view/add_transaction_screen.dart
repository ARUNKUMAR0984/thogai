import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/currency_helper.dart';


// Assuming the following BLOC/Repository imports:
import 'package:thogai/features/transactions/bloc/transaction_bloc.dart';
import 'package:thogai/features/transactions/bloc/transaction_event.dart';
import 'package:thogai/features/transactions/bloc/transaction_state.dart';
import 'package:thogai/repository/category_repository.dart';
import '../../../repository/transaction_repository.dart';

// --- CATEGORY DEFAULTS ---
final List<String> defaultExpenseCategories = [];
final List<String> defaultIncomeCategories = [];

// --------------------------------------------------------------------------
// ADD TRANSACTION SCREEN (ROOT WIDGET)
// --------------------------------------------------------------------------

class AddTransactionScreen extends StatelessWidget {
  const AddTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final bool initialIsExpense = args?['isExpense'] as bool? ?? true;

    return BlocProvider(
      create: (context) {
        final bloc = AddTransactionBloc(
          repository: TransactionRepository(),
        );
        bloc.add(TypeChanged(initialIsExpense));
        return bloc;
      },
      child: const AddTransactionView(),
    );
  }
}

// --------------------------------------------------------------------------
// ADD TRANSACTION VIEW
// --------------------------------------------------------------------------

class AddTransactionView extends StatelessWidget {
  const AddTransactionView({super.key});

  double amountAsDouble(String amount) {
    try {
      return double.parse(amount);
    } catch (_) {
      return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BlocListener<AddTransactionBloc, AddTransactionState>(
      listener: (context, state) {
        if (state.isSaved) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Transaction saved successfully!',
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
              backgroundColor: AppTheme.successColor(context),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage!,
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
              backgroundColor: AppTheme.errorColor(context),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardBackground(context),
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.close_rounded,
              color: AppTheme.textPrimary(context),
              size: 24,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Add Transaction',
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: AppTheme.textSecondary(context).withOpacity(0.1),
            ),
          ),
        ),
        body: BlocBuilder<AddTransactionBloc, AddTransactionState>(
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildAmountSection(context, state),
                        const SizedBox(height: 5),
                        _buildMainContent(context, state),
                      ],
                    ),
                  ),
                ),
                _buildBottomSection(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // UI COMPONENT BUILDERS
  // --------------------------------------------------------------------------

  Widget _buildAmountSection(BuildContext context, AddTransactionState state) {
    final bloc = context.read<AddTransactionBloc>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        final amountController = TextEditingController(text: state.amount);

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Enter Amount",
                    style: GoogleFonts.urbanist(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    autofocus: true,
                    style: GoogleFonts.urbanist(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary(context),
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "0.00",
                    ),
                    onChanged: (value) {
                      bloc.add(AmountChanged(value));
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor(context),
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Done", style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? (state.isExpense
                    ? [
                        AppTheme.errorColor(context).withOpacity(0.2),
                        AppTheme.errorColor(context).withOpacity(0.3),
                      ]
                    : [
                        AppTheme.successColor(context).withOpacity(0.2),
                        AppTheme.successColor(context).withOpacity(0.3),
                      ])
                : (state.isExpense
                    ? [const Color(0xFFFA385F), const Color.fromARGB(255, 246, 107, 128)]
                    : [const Color(0xFF00BFA5), const Color.fromARGB(255, 119, 231, 216)]),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: (state.isExpense
                            ? const Color(0xFFF44336)
                            : const Color(0xFF4CAF50))
                        .withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? (state.isExpense
                        ? AppTheme.errorColor(context).withOpacity(0.25)
                        : AppTheme.successColor(context).withOpacity(0.25))
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: isDark
                    ? Border.all(
                        color: state.isExpense
                            ? AppTheme.errorColor(context).withOpacity(0.4)
                            : AppTheme.successColor(context).withOpacity(0.4),
                        width: 1,
                      )
                    : null,
              ),
              child: Text(
                state.isExpense ? 'EXPENSE' : 'INCOME',
                style: GoogleFonts.urbanist(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? (state.isExpense
                          ? AppTheme.errorColor(context)
                          : AppTheme.successColor(context))
                      : Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<String>(
              future: CurrencyHelper.formatAmount(amountAsDouble(state.amount)),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return SizedBox(
                    height: 60,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: isDark
                            ? (state.isExpense
                                ? AppTheme.errorColor(context)
                                : AppTheme.successColor(context))
                            : Colors.white,
                      ),
                    ),
                  );
                }
                return Text(
                  snapshot.data!,
                  style: GoogleFonts.urbanist(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? (state.isExpense
                            ? AppTheme.errorColor(context)
                            : AppTheme.successColor(context))
                        : Colors.white,
                    height: 1,
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to enter amount',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: isDark
                    ? AppTheme.textSecondary(context)
                    : Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, AddTransactionState state) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaction Details',
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 20),
          _buildTypeToggle(context, state),
          const SizedBox(height: 16),
          _buildCategorySelector(context, state),
          const SizedBox(height: 12),
          _buildNotesField(context, state),
          const SizedBox(height: 12),
          _buildDateSelector(context, state),
        ],
      ),
    );
  }

  Widget _buildTypeToggle(BuildContext context, AddTransactionState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.elevatedCard(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.textSecondary(context).withOpacity(0.1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => context.read<AddTransactionBloc>().add(TypeChanged(false)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: !state.isExpense
                      ? (isDark
                          ? LinearGradient(
                              colors: [
                                AppTheme.successColor(context).withOpacity(0.3),
                                AppTheme.successColor(context).withOpacity(0.4),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : const LinearGradient(
                              colors: [Color(0xFF00BFA5), Color.fromARGB(255, 119, 231, 216)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ))
                      : null,
                  color: !state.isExpense ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: !state.isExpense && !isDark
                      ? [
                          BoxShadow(
                            color: const Color(0xFF00BFA5).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.arrow_circle_up_rounded,
                      color: !state.isExpense
                          ? (isDark
                              ? AppTheme.successColor(context)
                              : Colors.white)
                          : AppTheme.textSecondary(context),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Income',
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: !state.isExpense
                            ? (isDark
                                ? AppTheme.successColor(context)
                                : Colors.white)
                            : AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => context.read<AddTransactionBloc>().add(TypeChanged(true)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: state.isExpense
                      ? (isDark
                          ? LinearGradient(
                              colors: [
                                AppTheme.errorColor(context).withOpacity(0.3),
                                AppTheme.errorColor(context).withOpacity(0.4),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : const LinearGradient(
                              colors: [Colors.redAccent, Color.fromARGB(255, 246, 107, 128)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ))
                      : null,
                  color: state.isExpense ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: state.isExpense && !isDark
                      ? [
                          BoxShadow(
                            color: const Color(0xFFF44336).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.arrow_circle_down_rounded,
                      color: state.isExpense
                          ? (isDark
                              ? AppTheme.errorColor(context)
                              : Colors.white)
                          : AppTheme.textSecondary(context),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Expense',
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: state.isExpense
                            ? (isDark
                                ? AppTheme.errorColor(context)
                                : Colors.white)
                            : AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector(BuildContext context, AddTransactionState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showCategoryPicker(context, state),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.elevatedCard(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.textSecondary(context).withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? (state.isExpense
                            ? [
                                AppTheme.infoColor(context).withOpacity(0.3),
                                AppTheme.infoColor(context).withOpacity(0.4),
                              ]
                            : [
                                AppTheme.successColor(context).withOpacity(0.3),
                                AppTheme.successColor(context).withOpacity(0.4),
                              ])
                        : (state.isExpense
                            ? [const Color(0xFF2196F3), const Color(0xFF1976D2)]
                            : [const Color(0xFF4CAF50), const Color(0xFF388E3C)]),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isDark
                      ? []
                      : [
                          BoxShadow(
                            color: (state.isExpense
                                    ? const Color(0xFF2196F3)
                                    : const Color(0xFF4CAF50))
                                .withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Icon(
                  Icons.category_rounded,
                  color: isDark
                      ? (state.isExpense
                          ? AppTheme.infoColor(context)
                          : AppTheme.successColor(context))
                      : Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.category,
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.highlightCard(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppTheme.textMuted(context),
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesField(BuildContext context, AddTransactionState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.elevatedCard(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.textSecondary(context).withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.warningColor(context).withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.edit_note_rounded,
              color: AppTheme.warningColor(context),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              onChanged: (value) =>
                  context.read<AddTransactionBloc>().add(NotesChanged(value)),
              decoration: InputDecoration(
                hintText: 'Add a note (optional)',
                hintStyle: GoogleFonts.urbanist(
                  fontSize: 16,
                  color: AppTheme.textMuted(context),
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary(context),
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, AddTransactionState state) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showDatePicker(context, state),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.elevatedCard(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.textSecondary(context).withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: Color(0xFF9C27B0),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(state.date),
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.highlightCard(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppTheme.textMuted(context),
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context, AddTransactionState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.textSecondary(context).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _buildSaveButton(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context, AddTransactionState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: state.isLoading
            ? null
            : () => context.read<AddTransactionBloc>().add(SaveTransaction()),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.successColor(context),
          foregroundColor: isDark ? Colors.black : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: state.isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? Colors.black : Colors.white,
                  ),
                ),
              )
            : Text(
                'Save Transaction',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  // --- Date Picker Helper ---

  void _showDatePicker(BuildContext context, AddTransactionState state) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: state.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.successColor(context),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && context.mounted) {
      context.read<AddTransactionBloc>().add(DateChanged(pickedDate));
    }
  }

  // --- Category Picker Helper ---

  void _showCategoryPicker(BuildContext context, AddTransactionState state) {
    final bloc = context.read<AddTransactionBloc>();
    final categoryRepository = CategoryRepository();

    final allCustomCategories = categoryRepository
        .getCategories()
        .where((cat) => cat.type == (state.isExpense ? "expense" : "income"))
        .map((cat) => cat.name)
        .toSet();

    List<String> filteredCategories = [];

    if (state.isExpense) {
      filteredCategories = {
        ...defaultExpenseCategories.map((e) => e.toLowerCase()),
        ...allCustomCategories.where((name) =>
            !defaultIncomeCategories
                .map((e) => e.toLowerCase())
                .contains(name.toLowerCase()))
      }
          .map((e) => e[0].toUpperCase() + e.substring(1))
          .toList();

      if (!filteredCategories.contains("Other")) {
        filteredCategories.add("Other");
      }
    } else {
      filteredCategories = {
        ...defaultIncomeCategories.map((e) => e.toLowerCase()),
        ...allCustomCategories.where((name) =>
            defaultIncomeCategories
                .map((e) => e.toLowerCase())
                .contains(name.toLowerCase()))
      }
          .map((e) => e[0].toUpperCase() + e.substring(1))
          .toList();

      if (!filteredCategories.contains("Other")) {
        filteredCategories.add("Other");
      }
      if (filteredCategories.isEmpty) {
        filteredCategories.add("Salary");
      }
    }

    filteredCategories.sort();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.textSecondary(context).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  state.isExpense
                      ? 'Select Expense Category'
                      : 'Select Income Category',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/category_management')
                        .then((_) {
                      Navigator.pop(bottomSheetContext);
                      _showCategoryPicker(context, state);
                    });
                  },
                  child: Text(
                    "Add new Category",
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      color: AppTheme.infoColor(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  // Display default categories for the current type
                  ...((state.isExpense
                          ? defaultExpenseCategories
                          : defaultIncomeCategories)
                      .map((category) => ListTile(
                            title: Text(
                              category,
                              style: GoogleFonts.urbanist(
                                color: AppTheme.textPrimary(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: state.category == category
                                ? Icon(
                                    Icons.check_circle,
                                    color: AppTheme.successColor(context),
                                  )
                                : null,
                            onTap: () {
                              bloc.add(CategoryChanged(category));
                              Navigator.pop(bottomSheetContext);
                            },
                          ))),
                  Divider(
                    color: AppTheme.textSecondary(context).withOpacity(0.2),
                  ),

                  // Display custom categories
                  ...allCustomCategories
                      .where((cat) => !(defaultExpenseCategories
                              .contains(cat) ||
                          defaultIncomeCategories.contains(cat)))
                      .map((category) => ListTile(
                            title: Text(
                              category,
                              style: GoogleFonts.urbanist(
                                color: AppTheme.textPrimary(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: state.category == category
                                ? Icon(
                                    Icons.check_circle,
                                    color: AppTheme.successColor(context),
                                  )
                                : null,
                            onTap: () {
                              bloc.add(CategoryChanged(category));
                              Navigator.pop(bottomSheetContext);
                            },
                          )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}