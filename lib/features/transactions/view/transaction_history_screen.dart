import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/currency_helper.dart';
import 'package:thogai/models/category_model.dart';
import 'package:thogai/repository/category_repository.dart';
// Import AppTheme
import '../../../repository/transaction_repository.dart';
import '../../../models/transaction_model.dart';
import '../../../routes/app_routes.dart';
import '../bloc/transaction_history_bloc.dart';
import '../bloc/transaction_history_event.dart';
import '../bloc/transaction_history_state.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TransactionHistoryBloc(
        repository: TransactionRepository(),
      )..add(LoadTransactions()),
      child: const TransactionHistoryView(),
    );
  }
}

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({super.key});

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _showStats = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<TransactionHistoryBloc, TransactionHistoryState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading transactions...',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      color: AppTheme.textSecondary(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(context, state),
              SliverToBoxAdapter(child: _buildSearchBar(context, state)),
              SliverToBoxAdapter(child: _buildFilterChips(context, state)),
              if (_showStats && state.filteredTransactions.isNotEmpty)
                SliverToBoxAdapter(child: _buildStatsCards(context, state)),
              if (state.filteredTransactions.isEmpty)
                SliverFillRemaining(child: _buildEmptyState(context))
              else
                _buildTransactionList(context, state),
            ],
          );
        },
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, TransactionHistoryState state) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.cardBackground(context),
      elevation: 0,
      
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.elevatedCard(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _showStats ? Icons.assessment : Icons.assessment_outlined,
              color: AppTheme.textPrimary(context),
              size: 20,
            ),
          ),
          onPressed: () {
            setState(() {
              _showStats = !_showStats;
            });
          },
        ),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.elevatedCard(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.more_vert, 
              color: AppTheme.textPrimary(context), 
              size: 20
            ),
          ),
          onPressed: () => _showOptionsMenu(context),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaction History',
              style: GoogleFonts.urbanist(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary(context),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${state.filteredTransactions.length} transactions',
              style: GoogleFonts.urbanist(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, TransactionHistoryState state) {
    double totalIncome = 0;
    double totalExpense = 0;

    for (var transaction in state.filteredTransactions) {
      if (transaction.isExpense) {
        totalExpense += transaction.amount.abs();
      } else {
        totalIncome += transaction.amount.abs();
      }
    }

    final netBalance = totalIncome - totalExpense;

    return FadeTransition(
      opacity: _animationController,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Income',
                totalIncome,
                Icons.trending_up,
                AppTheme.successColor(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Expense',
                totalExpense,
                Icons.trending_down,
                AppTheme.errorColor(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Balance',
                netBalance,
                Icons.account_balance_wallet,
                netBalance >= 0 ? Theme.of(context).colorScheme.primary : AppTheme.warningColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, double amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context, color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          FutureBuilder<String>(
            future: CurrencyHelper.formatAmount(amount.abs()),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              }
              return Text(
                snapshot.data!,
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, TransactionHistoryState state) {
    final String searchQuery = state.searchQuery ?? ''; 

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: TextField(
        onChanged: (value) {
          context.read<TransactionHistoryBloc>().add(SearchTransactions(value));
        },
        decoration: InputDecoration(
          hintText: 'Search by title, category...',
          hintStyle: GoogleFonts.urbanist(
            fontSize: 14,
            color: AppTheme.textMuted(context),
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textMuted(context), size: 22),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: AppTheme.textMuted(context), size: 20),
                  onPressed: () {
                    context.read<TransactionHistoryBloc>().add(SearchTransactions(''));
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
        controller: TextEditingController(text: searchQuery)..selection = TextSelection.collapsed(offset: searchQuery.length),
        style: GoogleFonts.urbanist(
          fontSize: 14,
          color: AppTheme.textPrimary(context),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, TransactionHistoryState state) {
    final hasActiveFilters = state.startDate != null || 
                             state.selectedCategory != null || 
                             state.selectedType != null ||
                             (state.searchQuery?.isNotEmpty ?? false);

    return Container(
      height: 56,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          if (hasActiveFilters)
            _buildClearFiltersChip(context),
          _buildFilterChip(
            context,
            icon: Icons.calendar_today_rounded,
            label: state.startDate != null 
                ? '${DateFormat('MMM d').format(state.startDate!)} - ${DateFormat('MMM d').format(state.endDate!)}'
                : 'Date Range',
            isSelected: state.startDate != null,
            onTap: () => _showDateFilter(context),
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            context,
            icon: Icons.category_rounded,
            label: state.selectedCategory ?? 'Category',
            isSelected: state.selectedCategory != null,
            onTap: () => _showCategoryFilter(context),
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            context,
            icon: Icons.swap_vert_rounded,
            label: state.selectedType?.toUpperCase() ?? 'Type',
            isSelected: state.selectedType != null,
            onTap: () => _showTypeFilter(context),
          ),
        ],
      ),
    );
  }

  Widget _buildClearFiltersChip(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () {
          context.read<TransactionHistoryBloc>().add(ClearFilters());
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.errorColor(context).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.errorColor(context).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.clear_all_rounded, size: 18, color: AppTheme.errorColor(context)),
              const SizedBox(width: 6),
              Text(
                'Clear All',
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.errorColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected 
              ? Theme.of(context).colorScheme.primary
              : AppTheme.cardBackground(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? AppTheme.getCardShadow(context, color: Theme.of(context).colorScheme.primary)
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected 
                  ? Theme.of(context).colorScheme.onPrimary
                  : AppTheme.textSecondary(context),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.urbanist(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected 
                    ? Theme.of(context).colorScheme.onPrimary
                    : AppTheme.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, TransactionHistoryState state) {
    final groupedTransactions = state.groupedTransactions;
    final sortedDates = groupedTransactions.keys.toList();

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final dateKey = sortedDates[index];
          final transactions = groupedTransactions[dateKey]!;
          final displayDate = _getDisplayDate(dateKey);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getDateIcon(dateKey),
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      displayDate,
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              ...transactions.asMap().entries.map((entry) {
                final tx = entry.value;
                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 300 + (entry.key * 50)),
                  tween: Tween(begin: 0.0, end: 1.0),
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: _buildTransactionCard(context, tx),
                );
              }),
              if (index == sortedDates.length - 1)
                const SizedBox(height: 100),
            ],
          );
        },
        childCount: sortedDates.length,
      ),
    );
  }

  String _getDisplayDate(String dateKey) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    try {
      final date = DateFormat('dd MMM yyyy').parse(dateKey);
      final dateOnly = DateTime(date.year, date.month, date.day);
      
      if (dateOnly.isAtSameMomentAs(today)) {
        return 'Today';
      } else if (dateOnly.isAtSameMomentAs(yesterday)) {
        return 'Yesterday';
      } else if (now.difference(dateOnly).inDays < 7) {
        return DateFormat('EEEE').format(date);
      } else {
        return dateKey;
      }
    } catch (e) {
      return dateKey;
    }
  }

  IconData _getDateIcon(String dateKey) {
    final displayDate = _getDisplayDate(dateKey);
    if (displayDate == 'Today') return Icons.today_rounded;
    if (displayDate == 'Yesterday') return Icons.history_rounded;
    return Icons.calendar_today_rounded;
  }

  Widget _buildTransactionCard(BuildContext context, TransactionModel transaction) {
    final isExpense = transaction.isExpense;
    final categoryIcon = _getCategoryIcon(transaction.category);
    final categoryColor = _getCategoryColor(transaction.category, isExpense);
    final time = DateFormat('hh:mm a').format(transaction.date);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            _showTransactionActionsMenu(context, transaction);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: categoryColor.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    categoryIcon,
                    color: categoryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary(context),
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: categoryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              transaction.category,
                              style: GoogleFonts.urbanist(
                                fontSize: 11,
                                color: categoryColor,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.access_time_rounded, size: 12, color: AppTheme.textMuted(context)),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: GoogleFonts.urbanist(
                              fontSize: 12,
                              color: AppTheme.textSecondary(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FutureBuilder<String>(
                      future: CurrencyHelper.formatAmount(transaction.amount.abs()),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          );
                        }
                        return Text(
                          '${isExpense ? '-' : '+'}${snapshot.data!}',
                          style: GoogleFonts.urbanist(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isExpense 
                              ? AppTheme.errorColor(context)
                              : AppTheme.successColor(context),
                            letterSpacing: -0.5,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isExpense 
                          ? AppTheme.errorColor(context).withOpacity(0.1)
                          : AppTheme.successColor(context).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isExpense ? 'Expense' : 'Income',
                        style: GoogleFonts.urbanist(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isExpense 
                            ? AppTheme.errorColor(context)
                            : AppTheme.successColor(context),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 60,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Transactions Yet',
            style: GoogleFonts.urbanist(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Start tracking your expenses and income\nby adding your first transaction',
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: AppTheme.textSecondary(context),
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).colorScheme.primary,
        boxShadow: AppTheme.getElevatedShadow(context, color: Theme.of(context).colorScheme.primary),
      ),
      child: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addTransaction).then((_) {
            context.read<TransactionHistoryBloc>().add(LoadTransactions());
          });
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: Icon(Icons.add_rounded, color: Theme.of(context).colorScheme.onPrimary, size: 24),
        label: Text(
          'Add Transaction',
          style: GoogleFonts.urbanist(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'groceries':
      case 'supermarket':
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'salary':
      case 'income':
        return Icons.account_balance_wallet_rounded;
      case 'dinner':
      case 'food':
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'movie':
      case 'entertainment':
        return Icons.movie_rounded;
      case 'transport':
      case 'transportation':
        return Icons.directions_car_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'health':
        return Icons.local_hospital_rounded;
      case 'other':
        return Icons.category_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(String category, bool isExpense) {
    if (category.toLowerCase() == 'salary' || 
        category.toLowerCase() == 'income') {
      return const Color(0xFF00BFA5);
    }
    
    switch (category.toLowerCase()) {
      case 'groceries':
      case 'supermarket':
      case 'shopping':
        return const Color(0xFF6C63FF);
      case 'dinner':
      case 'food':
      case 'restaurant':
        return const Color(0xFFFFB300);
      case 'movie':
      case 'entertainment':
        return const Color(0xFF00A8E8);
      case 'transport':
      case 'transportation':
        return const Color(0xFFFF5252);
      case 'bills':
        return const Color(0xFF7C7C7C);
      case 'health':
        return const Color(0xFFFF6B9D);
      case 'other':
        return const Color(0xFF9B59B6);
      default:
        return const Color(0xFF95A5A6);
    }
  }
  
  void _showTransactionActionsMenu(BuildContext context, TransactionModel transaction) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.textMuted(context).withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              transaction.title,
              style: GoogleFonts.urbanist(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
             const SizedBox(height: 24),
             _buildOptionTile(
              context,
              icon: Icons.edit_rounded,
              title: 'Edit Transaction',
              subtitle: 'Modify this record',
              color: AppTheme.successColor(context),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                Navigator.pushNamed(
                  context, 
                  AppRoutes.editTransaction,
                  arguments: transaction,
                ).then((_) {
                  context.read<TransactionHistoryBloc>().add(LoadTransactions());
                });
              },
            ),
            const SizedBox(height: 12),
            _buildOptionTile(
              context,
              icon: Icons.delete_rounded,
              title: 'Delete Transaction',
              subtitle: 'Permanently remove this record',
              color: AppTheme.errorColor(context),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                _showDeleteConfirmationDialog(context, transaction);
              },
            ),
           
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, TransactionModel transaction) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: AppTheme.cardBackground(context),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor(context).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.delete_forever_rounded, color: AppTheme.errorColor(context), size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'Confirm Delete',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "${transaction.title}"? This action cannot be undone.',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: AppTheme.textSecondary(context),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Cancel',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary(context),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<TransactionHistoryBloc>().add(DeleteTransaction(transaction.id));
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.errorColor(context),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Delete',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showOptionsMenu(BuildContext context) {
    final bloc = context.read<TransactionHistoryBloc>();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) => Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.textMuted(context).withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Options',
              style: GoogleFonts.urbanist(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 24),
            _buildOptionTile(
              context,
              icon: Icons.filter_alt_off_rounded,
              title: 'Clear All Filters',
              subtitle: 'Reset all active filters',
              color: Theme.of(context).colorScheme.primary,
              onTap: () {
                bloc.add(ClearFilters());
                Navigator.pop(bottomSheetContext);
              },
            ),
            const SizedBox(height: 12),
            _buildOptionTile(
              context,
              icon: Icons.delete_forever_rounded,
              title: 'Clear All Transactions',
              subtitle: 'Permanently delete all records',
              color: AppTheme.errorColor(context),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                _showClearConfirmationDialog(context);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textMuted(context)),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: AppTheme.cardBackground(context),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor(context).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.warning_rounded, color: AppTheme.errorColor(context), size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'Confirm Delete',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete all transactions? This action cannot be undone.',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: AppTheme.textSecondary(context),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Cancel',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary(context),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<TransactionHistoryBloc>().add(ClearAllTransactions());
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.errorColor(context),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Delete All',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCategoryFilter(BuildContext context) {
    final bloc = context.read<TransactionHistoryBloc>();
    final categoryRepository = CategoryRepository();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) => FutureBuilder<List<CategoryModel>>(
        future: Future.value(categoryRepository.getCategories()),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.all(24),
              height: 300,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                ),
              ),
            );
          }

          final categories = snapshot.data ?? [];

          if (categories.isEmpty) {
            return Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted(context).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Categories',
                    style: GoogleFonts.urbanist(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Please add categories first',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }

          return Container(
            decoration: BoxDecoration(
              color: AppTheme.cardBackground(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppTheme.textMuted(context).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Select Category',
                  style: GoogleFonts.urbanist(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  constraints: const BoxConstraints(maxHeight: 450),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: categories.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final categoryIcon = _getCategoryIconFromString(category.icon);
                      final categoryColor = _getCategoryColor(category.name, category.getType() == 'income');
                      
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            bloc.add(FilterByCategory(category.name));
                            Navigator.pop(bottomSheetContext);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: categoryColor.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: categoryColor.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: categoryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    categoryIcon,
                                    color: categoryColor,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category.name,
                                        style: GoogleFonts.urbanist(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary(context),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        category.getType() == 'income' ? 'Income' : 'Expense',
                                        style: GoogleFonts.urbanist(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppTheme.textSecondary(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textMuted(context)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _getCategoryIconFromString(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'restaurant':
      case 'restaurant_rounded':
      case 'food':
        return Icons.restaurant_rounded;
      case 'shopping_bag':
      case 'shopping_bag_rounded':
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'directions_car':
      case 'directions_car_rounded':
      case 'transport':
        return Icons.directions_car_rounded;
      case 'movie':
      case 'movie_rounded':
      case 'entertainment':
        return Icons.movie_rounded;
      case 'receipt_long':
      case 'receipt_long_rounded':
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'local_hospital':
      case 'local_hospital_rounded':
      case 'health':
        return Icons.local_hospital_rounded;
      case 'account_balance_wallet':
      case 'account_balance_wallet_rounded':
      case 'income':
      case 'salary':
        return Icons.account_balance_wallet_rounded;
      case 'category':
      case 'category_rounded':
      case 'other':
        return Icons.category_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  void _showTypeFilter(BuildContext context) {
    final bloc = context.read<TransactionHistoryBloc>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.textMuted(context).withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Transaction Type',
              style: GoogleFonts.urbanist(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 24),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  bloc.add(FilterByType('income'));
                  Navigator.pop(bottomSheetContext);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor(context).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.successColor(context).withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor(context).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.trending_up, color: AppTheme.successColor(context), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Income',
                              style: GoogleFonts.urbanist(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Money received',
                              style: GoogleFonts.urbanist(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textMuted(context)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  bloc.add(FilterByType('expense'));
                  Navigator.pop(bottomSheetContext);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor(context).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.errorColor(context).withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor(context).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.trending_down, color: AppTheme.errorColor(context), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Expense',
                              style: GoogleFonts.urbanist(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Money spent',
                              style: GoogleFonts.urbanist(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textMuted(context)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showDateFilter(BuildContext context) async {
  final bloc = context.read<TransactionHistoryBloc>();
  final dateRange = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    builder: (context, child) {
      return Theme(
        data: ThemeData(
          brightness: Brightness.light, // ✅ Force light mode
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1976D2), // You can change this to your app's primary
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1976D2),
              textStyle: GoogleFonts.urbanist(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          dialogBackgroundColor: Colors.white,
        ),
        child: child!,
      );
    },
  );

  if (dateRange != null && context.mounted) {
    bloc.add(FilterByDate(
      startDate: dateRange.start,
      endDate: dateRange.end,
    ));
  }
}
}