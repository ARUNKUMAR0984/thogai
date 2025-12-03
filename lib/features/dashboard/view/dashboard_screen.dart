import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';
import 'package:thogai/core/utils/preference_helper.dart';
import '../../../repository/transaction_repository.dart';
import '../../../models/transaction_model.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/currency_helper.dart';

import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:showcaseview/showcaseview.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      builder: (context) => BlocProvider(
        create: (context) => DashboardBloc(
          repository: TransactionRepository(),
        )..add(LoadDashboardData()),
        child: const DashboardView(),
      ),
    );
  }
}

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  bool _isAdLoading = true;

  // Showcase keys
  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _analyticsKey = GlobalKey();
  final GlobalKey _financialSummaryKey = GlobalKey();
  final GlobalKey _addIncomeKey = GlobalKey();
  final GlobalKey _addExpenseKey = GlobalKey();
  final GlobalKey _insightsKey = GlobalKey();
  final GlobalKey _recentTransactionsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    
    // Check if this is the first time and start showcase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndStartShowcase();
    });
  }

  Future<void> _checkAndStartShowcase() async {
    final hasSeenTour = await PreferencesHelper.hasSeenDashboardTour();
    if (!hasSeenTour && mounted) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          ShowCaseWidget.of(context).startShowCase([
            _financialSummaryKey,
            _addIncomeKey,
            _addExpenseKey,
            _insightsKey,
            _recentTransactionsKey,
            _analyticsKey,
            _settingsKey,
          ]);
        }
      });
      await PreferencesHelper.setDashboardTourSeen(true);
    }
  }

  void _loadBannerAd() {
    setState(() => _isAdLoading = true);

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

  String _getFormattedDate() {
    final now = DateTime.now();
    return DateFormat('EEEE, d MMMM').format(now);
  }

  Map<String, dynamic> _calculateFinancialMetrics(
      double totalIncome, double totalExpense) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    final daysRemaining = daysInMonth - daysPassed + 1;

    double netFlow = totalIncome - totalExpense;
    double savingsRate = totalIncome > 0 ? (netFlow / totalIncome) * 100 : 0.0;
    double dailySpendTarget = daysRemaining > 0 ? netFlow / daysRemaining : 0;
    double timeElapsedPercentage = (daysPassed / daysInMonth) * 100;

    String savingsRateDisplay = '${savingsRate.toStringAsFixed(1)}%';
    String flowStatus = netFlow >= 0 ? 'Positive Flow' : 'Negative Flow';

    return {
      'netFlow': netFlow,
      'savingsRate': savingsRateDisplay,
      'flowStatus': flowStatus,
      'dailySpendTarget': dailySpendTarget,
      'timeElapsedPercentage': timeElapsedPercentage,
      'daysRemaining': daysRemaining,
      'currentSavingsRate': savingsRate,
    };
  }

  Widget _buildAdBottomBar(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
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
                        color: AppTheme.textMuted(context),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading) {
              return Center(
                child: CircularProgressIndicator(color: colorScheme.primary),
              );
            }

            if (state is DashboardError) {
              return Center(
                child: Text(
                  'Error: ${state.message}',
                  style: TextStyle(color: AppTheme.textPrimary(context)),
                ),
              );
            }

            if (state is DashboardLoaded) {
              final metrics = _calculateFinancialMetrics(
                  state.totalIncome, state.totalExpense);

              return Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        context.read<DashboardBloc>().add(LoadDashboardData());
                      },
                      color: colorScheme.primary,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(state.userName, context, isDark),
                              const SizedBox(height: 24),
                              _buildFinancialSummaryCard(
                                state.totalIncome,
                                state.totalExpense,
                                metrics['netFlow'] as double,
                                metrics['flowStatus'] as String,
                                context,
                              ),
                              const SizedBox(height: 20),
                              _buildActionButtons(context),
                              const SizedBox(height: 32),
                              _buildInsightsSection(metrics, context, isDark),
                              const SizedBox(height: 32),
                              _buildRecentTransactions(
                                  state.recentTransactions, context, isDark),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox();
          },
        ),
      ),
     
      bottomNavigationBar: _buildAdBottomBar(context, isDark),
    );
  }

  Widget _buildFinancialSummaryCard(double income, double expense,
      double netFlow, String flowStatus, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isPositive = netFlow >= 0;
    
    final Color flowColor = isPositive 
        ? AppTheme.successColor(context)
        : AppTheme.errorColor(context);
    
    return Showcase(
      key: _financialSummaryKey,
      title: 'Financial Summary',
      description: 'View your net flow for the last 30 days. This shows the difference between your total income and expenses, helping you understand your financial health at a glance.',
      targetPadding: const EdgeInsets.all(8),
      tooltipBackgroundColor: AppTheme.cardBackground(context),
      textColor: AppTheme.textPrimary(context),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    flowColor.withOpacity(0.15),
                    flowColor.withOpacity(0.25),
                  ]
                : [
                    flowColor.withOpacity(0.8),
                    flowColor.withOpacity(1.0),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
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
                    color: flowColor.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Net Flow (30 Days)',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: isDark 
                    ? AppTheme.textSecondary(context)
                    : Colors.white.withOpacity(0.85),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<String>(
              future: CurrencyHelper.formatAmount(netFlow),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDark ? flowColor : Colors.white,
                    ),
                  );
                }
                return Text(
                  snapshot.data!,
                  style: GoogleFonts.urbanist(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: isDark ? flowColor : Colors.white,
                    letterSpacing: -0.5,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFlowItem('Income ⬆️', income, context, true),
                _buildFlowItem('Expense ⬇️', expense, context, false),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? flowColor.withOpacity(0.2)
                      : Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(20),
                  border: isDark
                      ? Border.all(color: flowColor.withOpacity(0.3), width: 1)
                      : null,
                ),
                child: Text(
                  flowStatus,
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? flowColor : Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowItem(String title, double amount, BuildContext context, bool isIncome) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontSize: 13,
              color: isDark
                  ? AppTheme.textSecondary(context)
                  : Colors.white.withOpacity(0.85),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          FutureBuilder<String>(
            future: CurrencyHelper.formatAmount(amount),
            builder: (context, snapshot) {
              return Text(
                snapshot.data ?? '...',
                style: GoogleFonts.urbanist(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? (isIncome ? AppTheme.successColor(context) : AppTheme.errorColor(context))
                      : Colors.white,
                  letterSpacing: -0.3,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsSection(
      Map<String, dynamic> metrics, BuildContext context, bool isDark) {
    final dailySpendTarget = metrics['dailySpendTarget'] as double;
    final daysRemaining = metrics['daysRemaining'] as int;
    final currentSavingsRate = metrics['currentSavingsRate'] as double;

    final isNegativeTarget = dailySpendTarget < 0;
    final dailyTargetFuture =
        CurrencyHelper.formatAmount(dailySpendTarget.abs());

    String targetTitle =
        isNegativeTarget ? 'Daily Deficit' : 'Daily Spend Target';
    Color targetColor = isNegativeTarget 
        ? AppTheme.errorColor(context)
        : AppTheme.infoColor(context);
    String targetSubtitle = isNegativeTarget
        ? 'Avg deficit over next $daysRemaining days'
        : 'Remaining allowance over $daysRemaining days';
    IconData targetIcon = isNegativeTarget
        ? Icons.warning_rounded
        : Icons.monetization_on_rounded;

    return Showcase(
      key: _insightsKey,
      title: 'Financial Insights',
      description: 'Track your savings rate and daily spending targets. Tap on the Net Savings Rate to set your savings goal and monitor your progress throughout the month.',
      targetPadding: const EdgeInsets.all(8),
      tooltipBackgroundColor: AppTheme.cardBackground(context),
      textColor: AppTheme.textPrimary(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Financial Insights',
                style: GoogleFonts.urbanist(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.info_outline,
                  color: AppTheme.textSecondary(context),
                  size: 22,
                ),
                onPressed: () => _showDailyTargetInfo(context, daysRemaining),
                tooltip: 'Daily Spend Target Info',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FutureBuilder<double>(
                  future: PreferencesHelper.getSavingsRateGoal(),
                  builder: (context, snapshot) {
                    final goal = snapshot.data ?? 0.0;
                    final subtitle = goal == 0.0
                        ? 'Goal: Not Set (Tap to set)'
                        : 'Goal: ${goal.toStringAsFixed(0)}% (Tap to edit)';

                    return GestureDetector(
                      onTap: () => _showSavingsRateGoalDialog(context, goal),
                      child: _buildInsightTile(
                        context: context,
                        icon: Icons.savings_rounded,
                        title: 'Net Savings Rate',
                        value: metrics['savingsRate'] as String,
                        color: AppTheme.successColor(context),
                        subtitle: subtitle,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FutureBuilder<String>(
                  future: dailyTargetFuture,
                  builder: (context, snapshot) {
                    return _buildInsightTile(
                      context: context,
                      icon: targetIcon,
                      title: targetTitle,
                      value: snapshot.hasData
                          ? (isNegativeTarget
                              ? '- ${snapshot.data!}'
                              : snapshot.data!)
                          : '...',
                      color: targetColor,
                      subtitle: targetSubtitle,
                      showPlusSign: !isNegativeTarget,
                      isDark: isDark,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<double>(
            future: PreferencesHelper.getSavingsRateGoal(),
            builder: (context, snapshot) {
              final goal = snapshot.data ?? 0.0;
              if (goal > 0.0) {
                return _buildPaceIndicator(
                  context: context,
                  currentSavingsRate: currentSavingsRate,
                  savingsGoal: goal,
                  timeElapsedPercentage: metrics['timeElapsedPercentage'] as double,
                  isDark: isDark,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPaceIndicator({
    required BuildContext context,
    required double currentSavingsRate,
    required double savingsGoal,
    required double timeElapsedPercentage,
    required bool isDark,
  }) {
    final requiredSavingsSoFar = savingsGoal * (timeElapsedPercentage / 100);

    String paceText;
    Color paceColor;
    IconData paceIcon;
    double progressValue;

    final effectiveCurrentRate = currentSavingsRate.clamp(0.0, 100.0);

    if (effectiveCurrentRate >= savingsGoal * 0.95) {
      paceText = 'Ahead/On Track to meet ${savingsGoal.toStringAsFixed(0)}% goal!';
      paceColor = AppTheme.successColor(context);
      paceIcon = Icons.check_circle_rounded;
      progressValue = 1.0;
    } else if (effectiveCurrentRate >= requiredSavingsSoFar) {
      paceText = 'On Track (Current: ${effectiveCurrentRate.toStringAsFixed(1)}%)';
      paceColor = AppTheme.warningColor(context);
      paceIcon = Icons.trending_up_rounded;
      progressValue = effectiveCurrentRate / savingsGoal;
    } else {
      paceText = 'Falling Behind (Target: ${requiredSavingsSoFar.toStringAsFixed(1)}%)';
      paceColor = AppTheme.errorColor(context);
      paceIcon = Icons.warning_rounded;
      progressValue = effectiveCurrentRate / requiredSavingsSoFar.clamp(1.0, 100.0);
    }

    progressValue = progressValue.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.elevatedCard(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: paceColor.withOpacity(isDark ? 0.25 : 0.5),
          width: 1.5,
        ),
        boxShadow: AppTheme.getCardShadow(context, color: paceColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(paceIcon, color: paceColor, size: 24),
              const SizedBox(width: 10),
              Text(
                'Goal Tracking Pace',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            paceText,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: paceColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressValue,
              backgroundColor: isDark 
                  ? const Color(0xFF2A2A2A)
                  : Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(paceColor),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Goal Progress: ${(progressValue * 100).toStringAsFixed(0)}%',
            style: GoogleFonts.urbanist(
              fontSize: 12,
              color: AppTheme.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required String subtitle,
    required bool isDark,
    bool showPlusSign = false,
  }) {
    final bool isPositive = !value.startsWith('-') && !value.endsWith('%');
    final displayValue = showPlusSign && isPositive ? '+$value' : value;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.elevatedCard(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(isDark ? 0.2 : 0.3),
          width: 1.5,
        ),
        boxShadow: AppTheme.getCardShadow(context, color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontSize: 12,
              color: AppTheme.textSecondary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            displayValue,
            style: GoogleFonts.urbanist(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: GoogleFonts.urbanist(
              fontSize: 10,
              color: AppTheme.textMuted(context),
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showDailyTargetInfo(BuildContext context, int daysRemaining) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardBackground(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Daily Spend Target Info 🎯',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.bold,
              color: AppTheme.infoColor(context),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'This insight helps you manage your money for the remainder of the month.',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                Divider(
                  height: 24,
                  color: AppTheme.textSecondary(context).withOpacity(0.2),
                ),
                Text(
                  'Formula:',
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.elevatedCard(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Daily Target = (Total Income - Total Expense) / Remaining Days\n\nRemaining Days = $daysRemaining (including today)',
                    style: GoogleFonts.firaCode(
                      fontSize: 12,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                ),
                Divider(
                  height: 24,
                  color: AppTheme.textSecondary(context).withOpacity(0.2),
                ),
                Text(
                  'Interpretation:',
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppTheme.successColor(context),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'If Positive: Average amount you can spend daily without running a deficit.',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Got It',
                style: GoogleFonts.urbanist(
                  color: AppTheme.infoColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSavingsRateGoalDialog(BuildContext context, double currentGoal) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final TextEditingController controller = TextEditingController(
      text: currentGoal == 0.0 ? '' : currentGoal.toStringAsFixed(0),
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardBackground(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Set Savings Goal 💰',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.bold,
              color: AppTheme.successColor(context),
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter your desired net savings rate percentage goal (e.g., 20 for 20%).',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AppTheme.textPrimary(context)),
                  decoration: InputDecoration(
                    labelText: 'Goal Percentage',
                    labelStyle: TextStyle(color: AppTheme.textSecondary(context)),
                    hintText: 'e.g., 15',
                    hintStyle: TextStyle(color: AppTheme.textMuted(context)),
                    suffixText: '%',
                    filled: true,
                    fillColor: AppTheme.elevatedCard(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: AppTheme.successColor(context),
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a percentage';
                    }
                    final double? percent = double.tryParse(value);
                    if (percent == null || percent < 0 || percent > 100) {
                      return 'Enter a valid number between 0 and 100';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: GoogleFonts.urbanist(color: AppTheme.textMuted(context)),
              ),
            ),
            TextButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final double newGoal = double.parse(controller.text);
                  await PreferencesHelper.setSavingsRateGoal(newGoal);

                  if (dialogContext.mounted) Navigator.pop(dialogContext);

                  if (context.mounted) {
                    context.read<DashboardBloc>().add(LoadDashboardData());
                  }
                }
              },
              child: Text(
                'Save Goal',
                style: GoogleFonts.urbanist(
                  color: AppTheme.successColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(String userName, BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Hi $userName ',
                  style: GoogleFonts.urbanist(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const Text('👋', style: TextStyle(fontSize: 24)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _getFormattedDate(),
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: AppTheme.textSecondary(context),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Showcase(
              key: _settingsKey,
              title: 'Settings',
              description: 'Access app settings, manage your profile, set currency preferences, and customize your experience.',
              targetPadding: const EdgeInsets.all(8),
              tooltipBackgroundColor: AppTheme.cardBackground(context),
              textColor: AppTheme.textPrimary(context),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground(context),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppTheme.getCardShadow(context),
                ),
                child: IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.settings);
                  },
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Showcase(
              key: _analyticsKey,
              title: 'Analytics',
              description: 'View detailed analytics, charts, and reports about your spending patterns and financial trends over time.',
              targetPadding: const EdgeInsets.all(8),
              tooltipBackgroundColor: AppTheme.cardBackground(context),
              textColor: AppTheme.textPrimary(context),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground(context),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppTheme.getCardShadow(context),
                ),
                child: IconButton(
                  icon: const Icon(Icons.analytics),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.analytics_Screen);
                  },
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      children: [
        Expanded(
          child: Showcase(
            key: _addIncomeKey,
            title: 'Add Income',
            description: 'Tap here to record any income you receive, such as salary, freelance work, or any other earnings.',
            targetPadding: const EdgeInsets.all(8),
            tooltipBackgroundColor: AppTheme.cardBackground(context),
            textColor: AppTheme.textPrimary(context),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.addTransaction,
                    arguments: {'isExpense': false}).then((_) {
                  context.read<DashboardBloc>().add(LoadDashboardData());
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor(context),
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Add Income',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Showcase(
            key: _addExpenseKey,
            title: 'Add Expense',
            description: 'Record your expenses here. Track all your spending to understand where your money goes.',
            targetPadding: const EdgeInsets.all(8),
            tooltipBackgroundColor: AppTheme.cardBackground(context),
            textColor: AppTheme.textPrimary(context),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.addTransaction,
                    arguments: {'isExpense': true}).then((_) {
                  context.read<DashboardBloc>().add(LoadDashboardData());
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor(context),
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Add Expense',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTransactions(
      List<TransactionModel> transactions, BuildContext context, bool isDark) {
    return Showcase(
      key: _recentTransactionsKey,
      title: 'Recent Transactions',
      description: 'View your latest transactions at a glance. Tap "View All" to see your complete transaction history.',
      targetPadding: const EdgeInsets.all(8),
      tooltipBackgroundColor: AppTheme.cardBackground(context),
      textColor: AppTheme.textPrimary(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
                style: GoogleFonts.urbanist(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.transactionHistory);
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    color: AppTheme.infoColor(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (transactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'No transactions yet. Add your first!',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
              ),
            )
          else
            ...transactions.map((tx) => _buildTransactionItem(tx, context)),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(TransactionModel transaction, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpense = transaction.isExpense;
    final categoryIcon = _getCategoryIcon(transaction.category);
    final categoryColor = _getCategoryColor(transaction.category, context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.elevatedCard(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: categoryColor.withOpacity(isDark ? 0.15 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              categoryIcon,
              color: categoryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.category,
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          FutureBuilder<String>(
            future: CurrencyHelper.formatAmountWithSign(transaction.amount,
                isExpense: isExpense),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }
              return Text(
                snapshot.data!,
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isExpense
                      ? AppTheme.errorColor(context)
                      : AppTheme.successColor(context),
                ),
              );
            },
          ),
        ],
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
        return Icons.attach_money_rounded;
      case 'dinner':
      case 'food':
      case 'restaurant':
        return Icons.fastfood_rounded;
      case 'movie':
      case 'entertainment':
        return Icons.theater_comedy_rounded;
      case 'transport':
      case 'transportation':
        return Icons.directions_bus_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'health':
        return Icons.local_hospital_rounded;
      case 'other':
        return Icons.layers_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(String category, BuildContext context) {
    switch (category.toLowerCase()) {
      case 'groceries':
      case 'supermarket':
      case 'shopping':
        return AppTheme.infoColor(context);
      case 'salary':
      case 'income':
        return AppTheme.successColor(context);
      case 'dinner':
      case 'food':
      case 'restaurant':
        return AppTheme.warningColor(context);
      case 'movie':
      case 'entertainment':
        return const Color(0xFF9C27B0);
      case 'transport':
      case 'transportation':
        return AppTheme.errorColor(context);
      case 'bills':
        return const Color(0xFF607D8B);
      case 'health':
        return Colors.pink;
      case 'other':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}