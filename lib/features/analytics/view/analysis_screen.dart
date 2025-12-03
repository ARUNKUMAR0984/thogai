import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';
import 'package:thogai/models/transaction_model.dart';
import 'package:thogai/models/budget_model.dart';
import 'package:thogai/models/category_model.dart';
import 'package:thogai/repository/transaction_repository.dart';
import 'package:thogai/repository/budget_repository.dart';
import 'package:thogai/repository/category_repository.dart';
import 'package:thogai/core/utils/currency_helper.dart';
import 'package:thogai/routes/app_routes.dart';


class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late final TransactionRepository _transactionRepo;
  late final BudgetRepository _budgetRepo;
  late final CategoryRepository _categoryRepo;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  bool _isAdLoading = true;
  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  
  BudgetModel? _currentBudget;
  
  String _currencySymbol = '₹';
  bool _isLoadingData = true;

  final List<Color> _colorPalette = [
    Color(0xFF6366F1), // Indigo
    Color(0xFFEC4899), // Pink
    Color(0xFF8B5CF6), // Purple
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFF06B6D4), // Cyan
    Color(0xFFEF4444), // Red
  ];

  @override
  void initState() {
    super.initState();
    _transactionRepo = TransactionRepository();
    _budgetRepo = BudgetRepository();
    _categoryRepo = CategoryRepository();
    _loadData();
    _loadBannerAd();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoadingData = true;
    });

    final symbol = await CurrencyHelper.getCurrentSymbol();
    _transactions = _transactionRepo.getTransactions();
    _categories = _categoryRepo.getCategories();
    _currentBudget = _budgetRepo.getBudget(); 

    setState(() {
      _currencySymbol = symbol;
      _isLoadingData = false;
    });
  }

  void _loadBannerAd() {
    setState(() {
      _isAdLoading = true;
    });

    _bannerAd = BannerAd(
      adUnitId: AdHelper.dashboardBannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _isBannerAdLoaded = true;
            _isAdLoading = false;
          });
        },
        onAdFailedToLoad: (ad, err) {
          if (!mounted) return;
          setState(() {
            _isAdLoading = false;
            _isBannerAdLoaded = false;
          });
          ad.dispose();
          debugPrint('Dashboard BannerAd failed to load: $err');
        },
      ),
    );

    _bannerAd!.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    final format = NumberFormat.currency(
      locale: 'en_IN', 
      symbol: _currencySymbol, 
      decimalDigits: 0,
    );
    return format.format(amount);
  }

  double get totalIncome => _transactions.where((t) => !t.isExpense).fold(0.0, (s, t) => s + t.amount);
  double get totalExpense => _transactions.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
  double get totalSavings => totalIncome - totalExpense;

  Map<String, double> get categoryWiseExpenses {
    final Map<String, double> map = {};
    for (final t in _transactions.where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  double get thisMonthSpending {
    final now = DateTime.now();
    return _transactions
        .where((t) => t.isExpense && t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (s, t) => s + t.amount);
  }
  
  double get currentMonthBudgetUsed => thisMonthSpending;

  double get currentMonthBudgetUsedPercent {
    final budget = _currentBudget;
    final used = currentMonthBudgetUsed;
    if (budget == null || budget.monthlyGoal == 0) return 0.0;
    return (used / budget.monthlyGoal) * 100;
  }

  double get currentMonthBudgetRemaining {
    final budget = _currentBudget;
    final used = currentMonthBudgetUsed;
    if (budget == null) return 0.0;
    return budget.monthlyGoal - used;
  }

  double get lastMonthSpending {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1);
    return _transactions
        .where((t) => t.isExpense && t.date.month == lastMonth.month && t.date.year == lastMonth.year)
        .fold(0.0, (s, t) => s + t.amount);
  }

  double get averageDailySpending {
    final now = DateTime.now();
    if (now.day == 0) return 0;
    return thisMonthSpending / now.day;
  }

  double get averageTransactionAmount {
    final expenseCount = _transactions.where((t) => t.isExpense).length;
    if (expenseCount == 0) return 0;
    return totalExpense / expenseCount;
  }

  int get totalTransactions => _transactions.length;

  int get thisMonthTransactionCount {
    final now = DateTime.now();
    return _transactions
        .where((t) => t.date.month == now.month && t.date.year == now.year)
        .length;
  }

  String get topSpendingCategory {
    if (categoryWiseExpenses.isEmpty) return 'None';
    return categoryWiseExpenses.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  double get savingsRate {
    if (totalIncome == 0) return 0;
    return (totalSavings / totalIncome) * 100;
  }

  double get projectedMonthEndSpending {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    if (now.day == 0) return thisMonthSpending;
    return (thisMonthSpending / now.day) * daysInMonth;
  }

  Map<String, double> get last3MonthsAverage {
    final now = DateTime.now();
    final months = List.generate(3, (i) => DateTime(now.year, now.month - i - 1));
    
    double totalSpent = 0;
    for (final month in months) {
      totalSpent += _transactions
          .where((t) => t.isExpense && t.date.month == month.month && t.date.year == month.year)
          .fold(0.0, (s, t) => s + t.amount);
    }
    
    return {'average': totalSpent / 3};
  }

  String get spendingTrend {
    final avg = last3MonthsAverage['average'] ?? 0;
    if (avg == 0) return 'normal';
    if (thisMonthSpending > avg * 1.1) return 'above';
    if (thisMonthSpending < avg * 0.9) return 'below';
    return 'normal';
  }

  TransactionModel? get largestTransaction {
    final expenses = _transactions.where((t) => t.isExpense).toList();
    if (expenses.isEmpty) return null;
    return expenses.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  Map<int, double> get hourlySpendingPattern {
    final Map<int, double> pattern = {};
    for (final t in _transactions.where((t) => t.isExpense)) {
      final hour = t.date.hour;
      pattern[hour] = (pattern[hour] ?? 0) + t.amount;
    }
    return pattern;
  }

  String get mostActiveSpendingTime {
    if (hourlySpendingPattern.isEmpty) return 'N/A';
    final maxEntry = hourlySpendingPattern.entries.reduce((a, b) => a.value > b.value ? a : b);
    final hour = maxEntry.key;
    if (hour >= 6 && hour < 12) return 'Morning (6AM-12PM)';
    if (hour >= 12 && hour < 17) return 'Afternoon (12PM-5PM)';
    if (hour >= 17 && hour < 21) return 'Evening (5PM-9PM)';
    return 'Night (9PM-6AM)';
  }

  List<BarChartGroupData> _buildMonthlyTrendData() {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - (5 - i)));

    int x = 0;
    return months.map((m) {
      final income = _transactions
          .where((t) => !t.isExpense && t.date.month == m.month && t.date.year == m.year)
          .fold(0.0, (s, t) => s + t.amount);
      final expense = _transactions
          .where((t) => t.isExpense && t.date.month == m.month && t.date.year == m.year)
          .fold(0.0, (s, t) => s + t.amount);

      return BarChartGroupData(
        x: x++,
        barRods: [
          BarChartRodData(
            toY: income,
            color: AppTheme.successColor(context),
            width: 12,
            borderRadius: BorderRadius.circular(4),
          ),
          BarChartRodData(
            toY: expense,
            color: AppTheme.errorColor(context),
            width: 12,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  List<PieChartSectionData> _buildPieChartSections() {
    if (categoryWiseExpenses.isEmpty) return [];
    
    final total = categoryWiseExpenses.values.fold(0.0, (s, v) => s + v);
    if (total == 0) return [];
    
    int colorIndex = 0;

    return categoryWiseExpenses.entries.map((e) {
      final color = _colorPalette[colorIndex % _colorPalette.length];
      colorIndex++;
      final percent = (e.value / total) * 100;

      return PieChartSectionData(
        value: e.value,
        title: '${percent.toStringAsFixed(0)}%',
        color: color,
        radius: 60,
        titleStyle: GoogleFonts.urbanist(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildInsightCards() {
    return Column(
      children: [
        _buildMonthlyComparisonCard(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildInsightCard(
              'Avg Daily Spend',
              _formatCurrency(averageDailySpending),
              Icons.calendar_today_rounded,
              Color(0xFF8B5CF6),
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildInsightCard(
              'Savings Rate',
              '${savingsRate.toStringAsFixed(1)}%',
              Icons.trending_up_rounded,
              savingsRate >= 20 ? AppTheme.successColor(context) : AppTheme.warningColor(context),
            )),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildInsightCard(
              'Avg Transaction',
              _formatCurrency(averageTransactionAmount),
              Icons.receipt_long_rounded,
              Color(0xFF06B6D4),
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildInsightCard(
              'Total Transactions',
              '$totalTransactions',
              Icons.list_alt_rounded,
              Color(0xFFEC4899),
            )),
          ],
        ),
        const SizedBox(height: 12),
        _buildTopCategoryCard(),
        const SizedBox(height: 12),
        _buildSpendingTrendCard(),
      ],
    );
  }

  Widget _buildMonthlyComparisonCard() {
    final change = thisMonthSpending - lastMonthSpending;
    final lastMonth = lastMonthSpending == 0 ? 1 : lastMonthSpending;
    final changePercent = (change / lastMonth) * 100;
    final isIncrease = change > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isIncrease 
            ? [
                AppTheme.errorColor(context).withOpacity(0.15),
                AppTheme.errorColor(context).withOpacity(0.08),
              ]
            : [
                AppTheme.successColor(context).withOpacity(0.15),
                AppTheme.successColor(context).withOpacity(0.08),
              ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(
          context,
          color: isIncrease ? AppTheme.errorColor(context) : AppTheme.successColor(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground(context).withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isIncrease ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  color: isIncrease ? AppTheme.errorColor(context) : AppTheme.successColor(context),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Comparison',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${isIncrease ? '+' : ''}${changePercent.toStringAsFixed(1)}% vs last month',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This Month',
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(thisMonthSpending),
                    style: GoogleFonts.urbanist(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Last Month',
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(lastMonthSpending),
                    style: GoogleFonts.urbanist(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMuted(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingTrendCard() {
    final trend = spendingTrend;
    final avg = last3MonthsAverage['average'] ?? 0;
    final projected = projectedMonthEndSpending;
    
    Color trendColor;
    IconData trendIcon;
    String trendText;
    
    if (trend == 'above') {
      trendColor = AppTheme.errorColor(context);
      trendIcon = Icons.trending_up_rounded;
      trendText = 'Above Average';
    } else if (trend == 'below') {
      trendColor = AppTheme.successColor(context);
      trendIcon = Icons.trending_down_rounded;
      trendText = 'Below Average';
    } else {
      trendColor = AppTheme.infoColor(context);
      trendIcon = Icons.trending_flat_rounded;
      trendText = 'On Track';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: trendColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(trendIcon, color: trendColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spending Pattern',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trendText,
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: trendColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3-Month Avg',
                      style: GoogleFonts.urbanist(
                        fontSize: 11,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatCurrency(avg),
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Projected End',
                      style: GoogleFonts.urbanist(
                        fontSize: 11,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatCurrency(projected),
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 12,
              color: AppTheme.textSecondary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCategoryCard() {
    if (categoryWiseExpenses.isEmpty) return SizedBox.shrink();
    
    final topCategory = categoryWiseExpenses.entries.reduce((a, b) => a.value > b.value ? a : b);
    final percentage = totalExpense > 0 ? (topCategory.value / totalExpense) * 100 : 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.star_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top Spending Category',
                  style: GoogleFonts.urbanist(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  topCategory.key,
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatCurrency(topCategory.value),
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(0)}% of total',
                style: GoogleFonts.urbanist(
                  fontSize: 11,
                  color: AppTheme.textSecondary(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialOverview() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getElevatedShadow(
          context,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOverviewItem('Income', totalIncome, Icons.arrow_downward_rounded),
              Container(
                width: 1,
                height: 40,
                color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.3),
              ),
              _buildOverviewItem('Expenses', totalExpense, Icons.arrow_upward_rounded),
              Container(
                width: 1,
                height: 40,
                color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.3),
              ),
              _buildOverviewItem('Balance', totalSavings, Icons.account_balance_wallet_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewItem(String label, double amount, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.urbanist(
              color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatCurrency(amount),
            style: GoogleFonts.urbanist(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingInsights() {
    final largest = largestTransaction;
    final activeTime = mostActiveSpendingTime;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_rounded,
                color: AppTheme.warningColor(context),
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Spending Insights',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInsightRow(
            Icons.shopping_bag_rounded,
            'Largest Purchase',
            largest != null ? _formatCurrency(largest.amount) : 'N/A',
            largest?.category ?? '',
            Color(0xFFEC4899),
          ),
          const SizedBox(height: 12),
          _buildInsightRow(
            Icons.access_time_rounded,
            'Most Active Time',
            activeTime,
            'Peak spending period',
            Color(0xFF06B6D4),
          ),
          const SizedBox(height: 12),
          _buildInsightRow(
            Icons.pie_chart_rounded,
            'This Month Activity',
            '$thisMonthTransactionCount transactions',
            thisMonthTransactionCount > 0 
              ? 'Avg: ${_formatCurrency(thisMonthSpending / thisMonthTransactionCount)} per txn'
              : 'No transactions yet',
            Color(0xFF8B5CF6),
          ),
        ],
      ),
    );
  }

  Widget _buildAdBottomBar() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: SafeArea(
        top: false,
        child: _isAdLoading
            ? Container(
                height: 50,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.textMuted(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Loading Ad...',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : _isBannerAdLoaded && _bannerAd != null
                ? Container(
                    alignment: Alignment.center,
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  )
                : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildInsightRow(IconData icon, String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.urbanist(
                    fontSize: 11,
                    color: AppTheme.textSecondary(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.urbanist(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.urbanist(
                      fontSize: 10,
                      color: AppTheme.textMuted(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPieChart() {
    if (categoryWiseExpenses.isEmpty) return SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category Distribution',
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: _buildPieChartSections(),
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: categoryWiseExpenses.entries.toList().asMap().entries.map((entry) {
              final color = _colorPalette[entry.key % _colorPalette.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    entry.value.key,
                    style: GoogleFonts.urbanist(
                      fontSize: 11,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BudgetModel? budget, double usedPercent, double remaining) {
    if (budget == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.getCardShadow(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Budget Status',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No budget currently set. Set a budget to track your goals!',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: AppTheme.errorColor(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Budget Status',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'click here for detailed analysis',
                    style: GoogleFonts.urbanist(
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.successColor(context),
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.mybudget);
                    },
                    child: Icon(
                      Icons.arrow_right_alt,
                      size: 35,
                      color: AppTheme.successColor(context),
                    ),
                  )
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 120,
                      width: 120,
                      child: CircularProgressIndicator(
                        value: (usedPercent / 100).clamp(0.0, 1.0),
                        strokeWidth: 12,
                        backgroundColor: AppTheme.elevatedCard(context),
                        valueColor: AlwaysStoppedAnimation(
                          usedPercent >= 90
                              ? AppTheme.errorColor(context)
                              : usedPercent >= 70
                                  ? AppTheme.warningColor(context)
                                  : AppTheme.successColor(context),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${usedPercent.toStringAsFixed(0)}%',
                          style: GoogleFonts.urbanist(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                        Text(
                          'used',
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            color: AppTheme.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remaining',
                      style: GoogleFonts.urbanist(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatCurrency(remaining),
                      style: GoogleFonts.urbanist(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Goal: ${_formatCurrency(budget.monthlyGoal)}',
                        style: GoogleFonts.urbanist(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(List<BarChartGroupData> barGroups) {
    if (barGroups.isEmpty) return SizedBox.shrink();

    double maxY = barGroups.map((g) => g.barRods.map((r) => r.toY).fold(0.0, (a, b) => a > b ? a : b)).fold(0.0, (s, v) => s > v ? s : v) * 1.2;
    maxY = maxY.clamp(100.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '6-Month Trend',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
              ),
              Row(
                children: [
                  _buildLegendItem('Income', AppTheme.successColor(context)),
                  const SizedBox(width: 12),
                  _buildLegendItem('Expense', AppTheme.errorColor(context)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barGroups: barGroups,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Theme.of(context).dividerColor,
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final now = DateTime.now();
                        final months = List.generate(
                          6,
                          (i) => DateTime(now.year, now.month - (5 - i)),
                        );
                        final idx = value.toInt();
                        if (idx >= 0 && idx < months.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('MMM').format(months[idx]),
                              style: GoogleFonts.urbanist(
                                fontSize: 11,
                                color: AppTheme.textSecondary(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 11,
            color: AppTheme.textSecondary(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown() {
    if (categoryWiseExpenses.isEmpty) return SizedBox.shrink();

    final total = categoryWiseExpenses.values.fold(0.0, (s, v) => s + v);
    if (total == 0) return SizedBox.shrink();
    
    int colorIndex = 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending by Category',
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 16),
          ...categoryWiseExpenses.entries.map((e) {
            final color = _colorPalette[colorIndex % _colorPalette.length];
            colorIndex++;
            final percent = (e.value / total) * 100;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            e.key,
                            style: GoogleFonts.urbanist(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _formatCurrency(e.value),
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent / 100,
                      backgroundColor: AppTheme.elevatedCard(context),
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'Analytics',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          backgroundColor: AppTheme.cardBackground(context),
          elevation: 0,
          centerTitle: true,
        ),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      );
    }
    
    final BudgetModel? budget = _currentBudget;
    final double usedPercent = currentMonthBudgetUsedPercent;
    final double remaining = currentMonthBudgetRemaining;
    final List<BarChartGroupData> barGroups = _buildMonthlyTrendData();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary(context),
          ),
        ),
        backgroundColor: AppTheme.cardBackground(context),
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: Theme.of(context).colorScheme.primary,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildFinancialOverview(),
              const SizedBox(height: 20),
              _buildInsightCards(),
              const SizedBox(height: 20),
              _buildBudgetCard(budget, usedPercent, remaining),
              const SizedBox(height: 20),
              _buildAdBottomBar(),
              const SizedBox(height: 20),
              _buildChartCard(barGroups),
              const SizedBox(height: 20),
              _buildCategoryPieChart(),
              const SizedBox(height: 20),
              _buildCategoryBreakdown(),
              const SizedBox(height: 20),
              _buildSpendingInsights(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}