import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';
import 'package:thogai/core/widgets/Premiumfeature.dart';
import 'package:thogai/routes/app_routes.dart';
import 'dart:math' as math;
import '../bloc/budget_bloc.dart';
import '../bloc/budget_event.dart';
import '../bloc/budget_state.dart';
import 'package:thogai/core/utils/currency_helper.dart';


class MyBudgetScreen extends StatefulWidget {
  const MyBudgetScreen({super.key});

  @override
  State<MyBudgetScreen> createState() => _MyBudgetScreenState();
}

class _MyBudgetScreenState extends State<MyBudgetScreen> {
  BannerAd? _bannerAd;
  RewardedAd? _rewardedAd;
  bool _isBannerAdLoaded = false;
  bool _isAdLoading = true;
  bool _isRewardedAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadRewardedAd();
  }

  @override
  void dispose(){
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  void _loadRewardedAd() {
    if (_isRewardedAdLoaded) return; 

    setState(() {
      _isRewardedAdLoaded = false;
    });

    RewardedAd.load(
      adUnitId: AdHelper.RewardedAd,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          debugPrint('RewardedAd loaded.');
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _rewardedAd = ad;
            _isRewardedAdLoaded = true;
          });
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('RewardedAd failed to load: $error');
          if (!mounted) return;
          setState(() {
            _rewardedAd = null;
            _isRewardedAdLoaded = false;
          });
        },
      ),
    );
  }

  void _showRewardedAd(VoidCallback onReward) {
    if (_rewardedAd == null) {
      debugPrint('Warning: Rewarded ad not ready.');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad not ready. Please try again in a moment.')),
      );
      _loadRewardedAd();
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (RewardedAd ad) => debugPrint('$ad onAdShowedFullScreenContent.'),
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        debugPrint('$ad onAdDismissedFullScreenContent.');
        ad.dispose();
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        debugPrint('$ad onAdFailedToShowFullScreenContent: $error');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to show ad.')),
        );
        ad.dispose();
        _loadRewardedAd();
      },
    );

    _rewardedAd!.setImmersiveMode(true);
    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        debugPrint('User earned reward: ${reward.amount} ${reward.type}');
        onReward();
      },
    );

    setState(() {
      _rewardedAd = null;
      _isRewardedAdLoaded = false;
    });
  }
  
  double _calculateTimeElapsedPercentage() {
    final now = DateTime.now();
    final dayOfMonth = now.day;
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    if (daysInMonth == 0) return 0.0;
    return (dayOfMonth / daysInMonth) * 100;
  }

  Color _getPrimaryColor(BuildContext context, double actualPercentage, double expectedPercentage) {
    final velocityDiff = actualPercentage - expectedPercentage;
    
    if (actualPercentage >= 100) return AppTheme.errorColor(context);
    if (actualPercentage >= 85 || velocityDiff >= 15) return AppTheme.errorColor(context);
    if (velocityDiff > 5) return AppTheme.warningColor(context);
    if (velocityDiff >= -5) return AppTheme.successColor(context);
    return AppTheme.infoColor(context);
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

  String _getStatusMessage(double actualPercentage, double expectedPercentage) {
    final velocityDiff = actualPercentage - expectedPercentage;

    if (actualPercentage >= 100) {
      return 'Budget Exceeded! Adjust spending or goal.';
    }
    
    if (velocityDiff >= 15) {
      return 'Warning! Spending ${velocityDiff.toStringAsFixed(0)}% faster than expected.';
    }

    if (velocityDiff > 5) {
      return 'High Spending. Monitor expenses closely.';
    }
    
    if (velocityDiff < -5) {
      return 'Great Pace! You\'re ${velocityDiff.abs().toStringAsFixed(0)}% behind expected spending.';
    }
    
    return 'On Track. Keep up the great work!';
  }

  double _calculateDailyRemaining(double remaining) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysRemaining = daysInMonth - now.day + 1;
    if (daysRemaining <= 0) return remaining;
    return (remaining / daysRemaining);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthName = _getMonthName(now.month);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysRemaining = daysInMonth - now.day + 1;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardBackground(context),
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Monthly Budget',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary(context),
              ),
            ),
            Text(
              '$monthName Goal: $daysRemaining days left',
              style: GoogleFonts.urbanist(
                fontSize: 12,
                color: AppTheme.textSecondary(context),
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary(context)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<BudgetBloc, BudgetState>(
        builder: (context, state) {
          if (state is BudgetLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          }

          if (state is BudgetError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor(context)),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading budget: ${state.message}',
                    style: TextStyle(color: AppTheme.textPrimary(context)),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<BudgetBloc>().add(LoadBudget());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is BudgetLoaded) {
            final expectedPercentage = state.expectedPercentage > 0.0
                ? state.expectedPercentage
                : _calculateTimeElapsedPercentage();
                
            final dynamicColor = _getPrimaryColor(context, state.percentage, expectedPercentage);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBudgetCard(context, state, dynamicColor, expectedPercentage),
                  const SizedBox(height: 16),
                  _buildSpendingVelocityCard(context, state, dynamicColor, expectedPercentage),
                  const SizedBox(height: 16),
                  _buildAdBottomBar(context),
                  const SizedBox(height: 16),
                  _buildInsights(context, state, dynamicColor, expectedPercentage),
                  const SizedBox(height: 16),
                  _buildProgressBarCard(context, state, dynamicColor),
                  const SizedBox(height: 16),
                  if (state.isCloseToLimit) _buildWarningBanner(context),
                  const SizedBox(height: 16),
                  _buildQuickActionsCard(context, state),
                
                  const SizedBox(height: 80),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<BudgetBloc>().add(LoadBudget());
          _loadBannerAd();
          _loadRewardedAd();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Budget data refreshing...'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        label: const Text('Refresh'),
        icon: const Icon(Icons.refresh),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }

  Widget _buildBudgetCard(BuildContext context, BudgetLoaded state, Color color, double expectedPercentage) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.cardBackground(context),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context, color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly Goal',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary(context),
                ),
              ),
              Row(
                children: [
                  FutureBuilder<String>(
                    future: CurrencyHelper.formatAmount(state.monthlyGoal),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: color,
                          ),
                        );
                      }
                      return Text(
                        snapshot.data!,
                        style: GoogleFonts.urbanist(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: AppTheme.textSecondary(context), size: 20),
                    onPressed: () => _showEditBudgetDialog(context, state.monthlyGoal),
                    tooltip: 'Edit Goal',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildCircularProgress(context, state, color),
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _getStatusMessage(state.percentage, expectedPercentage),
                textAlign: TextAlign.center,
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularProgress(BuildContext context, BudgetLoaded state, Color color) {
    return Center(
      child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(220, 220),
              painter: CircularProgressPainter(
                percentage: state.percentage,
                strokeWidth: 20,
                progressColor: color,
                backgroundColor: Theme.of(context).dividerColor,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.remaining >= 0 ? 'Remaining' : 'Overspent',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 4),
                FutureBuilder<String>(
                  future: CurrencyHelper.formatAmount(state.remaining.abs()),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return CircularProgressIndicator(color: color);
                    }
                    return Text(
                      snapshot.data!,
                      style: GoogleFonts.urbanist(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                FutureBuilder<String>(
                  future: CurrencyHelper.formatAmount(state.spent),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SizedBox();
                    }
                    return Text.rich(
                      TextSpan(
                        text: 'Spent: ',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          color: AppTheme.textMuted(context),
                        ),
                        children: [
                          TextSpan(
                            text: snapshot.data!,
                            style: GoogleFonts.urbanist(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingVelocityCard(BuildContext context, BudgetLoaded state, Color color, double expectedPercentage) {
    final actualPercentage = state.percentage;
    final velocityDiff = actualPercentage - expectedPercentage;
    
    bool isAhead = velocityDiff > 5;
    bool isBehind = velocityDiff < -5;

    final isUserOverriding = state.expectedPercentage > 0.0;
    final displayExpectedPercentage = expectedPercentage;
    final expectedLabel = isUserOverriding ? 'Custom Expected' : 'Time Elapsed';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.speed, color: AppTheme.infoColor(context), size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Spending Velocity',
                    style: GoogleFonts.urbanist(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.tune, color: AppTheme.infoColor(context), size: 20),
                onPressed: () {
                  _showFeatureInfoDialog(context, state.expectedPercentage);
                },
                tooltip: 'Set Expected Pace',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildVelocityBar(context, displayExpectedPercentage, actualPercentage, color, expectedLabel),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildVelocityIndicator(context, expectedLabel, displayExpectedPercentage, AppTheme.textSecondary(context)),
              _buildVelocityIndicator(context, 'Actual', actualPercentage, color),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAhead 
                  ? AppTheme.warningColor(context).withOpacity(0.1)
                  : isBehind 
                      ? AppTheme.successColor(context).withOpacity(0.1)
                      : AppTheme.infoColor(context).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  isAhead 
                      ? Icons.trending_up 
                      : isBehind 
                          ? Icons.trending_down 
                          : Icons.trending_flat,
                  color: isAhead 
                      ? AppTheme.warningColor(context)
                      : isBehind 
                          ? AppTheme.successColor(context)
                          : AppTheme.infoColor(context),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAhead
                        ? 'Spending ${velocityDiff.abs().toStringAsFixed(1)}% faster than expected'
                        : isBehind
                            ? 'Spending ${velocityDiff.abs().toStringAsFixed(1)}% slower than expected'
                            : 'On pace with expected spending',
                    style: GoogleFonts.urbanist(
                      fontSize: 13,
                      color: isAhead 
                          ? AppTheme.warningColor(context)
                          : isBehind 
                              ? AppTheme.successColor(context)
                              : AppTheme.infoColor(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVelocityBar(BuildContext context, double expected, double actual, Color color, String expectedLabel) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                expectedLabel,
                style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary(context)),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: (expected / 100).clamp(0.0, 1.0),
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppTheme.textSecondary(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                'Actual',
                style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary(context)),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: (actual / 100).clamp(0.0, 1.0),
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVelocityIndicator(BuildContext context, String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary(context)),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressBarCard(BuildContext context, BudgetLoaded state, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Budget Breakdown',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              Text(
                '${state.percentage.toStringAsFixed(1)}%',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (state.percentage / 100).clamp(0.0, 1.0),
              backgroundColor: Theme.of(context).dividerColor.withOpacity(0.3),
              color: color,
              minHeight: 16,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBreakdownItem(context, 'Spent', state.spent, color),
              _buildBreakdownItem(context, 'Remaining', state.remaining, AppTheme.textSecondary(context)),
              _buildBreakdownItem(context, 'Goal', state.monthlyGoal, AppTheme.infoColor(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(BuildContext context, String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 12,
            color: AppTheme.textSecondary(context),
          ),
        ),
        const SizedBox(height: 4),
        FutureBuilder<String>(
          future: CurrencyHelper.formatAmount(amount.abs()),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              );
            }
            return Text(
              snapshot.data!,
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionsCard(BuildContext context, BudgetLoaded state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  icon: Icons.add_circle_outline,
                  label: 'Add Expense',
                  color: AppTheme.infoColor(context),
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.addTransaction);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  context,
                  icon: Icons.category_outlined,
                  label: 'Categories',
                  color: Theme.of(context).colorScheme.secondary,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.categoryManagement);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  icon: Icons.bar_chart,
                  label: 'Reports',
                  color: AppTheme.warningColor(context),
                  onTap: () {
                     Navigator.pushNamed(context,AppRoutes.reports_screen);
                  },
                ),
              ),
               const SizedBox(width: 12),
               Expanded(
                 child: Container(),
               )
            ],
          ),
        ],
      ),
    );
  }

Widget _buildAdBottomBar(BuildContext context) {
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

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsights(BuildContext context, BudgetLoaded state, Color color, double expectedPercentage) {
    final dailyRemaining = _calculateDailyRemaining(state.remaining);
    final velocityDiff = state.percentage - expectedPercentage;
    
    String projectionText;
    Color projectionColor;

    if (state.percentage >= 100) {
      projectionText = 'Over Budget';
      projectionColor = AppTheme.errorColor(context);
    } else if (velocityDiff > 5) {
      projectionText = 'Risk Overrun';
      projectionColor = AppTheme.warningColor(context);
    } else if (velocityDiff < -5) {
      projectionText = 'Ahead of Pace';
      projectionColor = AppTheme.successColor(context);
    } else {
      projectionText = 'On Track';
      projectionColor = AppTheme.infoColor(context);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key Insights',
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 16),
          _buildInsightRow(
            context,
            icon: Icons.calendar_today,
            title: 'Daily Remaining Budget',
            amount: dailyRemaining,
            valueColor: dailyRemaining < 0 ? AppTheme.errorColor(context) : color,
          ),
          _buildInsightRow(
            context,
            icon: Icons.show_chart,
            title: 'Percentage Used',
            value: '${state.percentage.toStringAsFixed(1)}%',
            valueColor: color,
          ),
          _buildInsightRow(
            context,
            icon: Icons.trending_up,
            title: 'Spending Projection',
            value: projectionText,
            valueColor: projectionColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? value,
    double? amount,
    required Color valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.infoColor(context).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.infoColor(context), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: AppTheme.textPrimary(context),
              ),
            ),
          ),
          if (amount != null)
            FutureBuilder<String>(
              future: CurrencyHelper.formatAmount(amount.abs()),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: valueColor),
                  );
                }
                return Text(
                  snapshot.data!,
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  ),
                );
              },
            )
          else if (value != null)
            Text(
              value,
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.warningColor(context).withOpacity(0.1),
            AppTheme.warningColor(context).withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warningColor(context).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: AppTheme.warningColor(context),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'High Usage Alert:\nConsider scaling back on discretionary spending.',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: AppTheme.textPrimary(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpgradeCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.elevatedCard(context),
            Theme.of(context).colorScheme.primary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getElevatedShadow(context),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upgrade to Premium',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Unlock auto categorization, detailed reports, and more.',
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Upgrade feature coming soon!')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      'Upgrade Now',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.upgrade,
              color: Theme.of(context).colorScheme.primary,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }
}

class CircularProgressPainter extends CustomPainter {
  final double percentage;
  final double strokeWidth;
  final Color progressColor;
  final Color backgroundColor;

  CircularProgressPainter({
    required this.percentage,
    required this.strokeWidth,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final foregroundPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    final effectivePercentage = percentage.clamp(0.0, 100.0);
    final sweepAngle = 2 * math.pi * (effectivePercentage / 100);
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

void _showFeatureInfoDialog(BuildContext context, double currentExpectedPercentage) {
  double initialSliderValue;
  if (currentExpectedPercentage > 0.0) {
    initialSliderValue = currentExpectedPercentage.clamp(0.0, 100.0);
  } else {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    initialSliderValue = (now.day / daysInMonth) * 100;
  }
  
  double sliderValue = initialSliderValue;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setLocalState) {
          final isTimeBased = sliderValue <= 0.0;
          final timeElapsedValue = (isTimeBased && currentExpectedPercentage <= 0.0) 
              ? (DateTime.now().day / DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day) * 100 
              : 0.0;

          return AlertDialog(
            backgroundColor: AppTheme.cardBackground(dialogContext),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.infoColor(dialogContext).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.speed,
                    color: AppTheme.infoColor(dialogContext),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Custom Expected Pace',
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: AppTheme.textPrimary(dialogContext),
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What is this feature?',
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.infoColor(dialogContext),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Set your own expected spending pace instead of using the automatic time-based calculation. This helps you track whether you\'re spending faster or slower than your personal plan.',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      color: AppTheme.textSecondary(dialogContext),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.elevatedCard(dialogContext),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.infoColor(dialogContext).withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: AppTheme.infoColor(dialogContext),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'How it helps you:',
                              style: GoogleFonts.urbanist(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppTheme.textPrimary(dialogContext),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildBulletPoint(dialogContext, 'Plan your spending based on upcoming expenses'),
                        _buildBulletPoint(dialogContext, 'Get warned if you\'re spending too fast'),
                        _buildBulletPoint(dialogContext, 'Stay on track with your budget goals'),
                        _buildBulletPoint(dialogContext, 'Adjust your pace throughout the month'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Theme.of(dialogContext).dividerColor),
                  const SizedBox(height: 16),
                  Text(
                    'Set Your Expected Pace',
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.infoColor(dialogContext),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Adjust the percentage of your budget you plan to spend by the end of today.',
                    style: GoogleFonts.urbanist(
                      fontSize: 13,
                      color: AppTheme.textSecondary(dialogContext),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Expected %: ',
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary(dialogContext),
                        ),
                      ),
                      Text(
                        isTimeBased && currentExpectedPercentage <= 0.0
                            ? '${timeElapsedValue.toStringAsFixed(0)}% (Auto)'
                            : '${sliderValue.toStringAsFixed(0)}%',
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.bold, 
                          fontSize: 18, 
                          color: AppTheme.infoColor(dialogContext),
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(dialogContext).copyWith(
                      activeTrackColor: AppTheme.infoColor(dialogContext),
                      inactiveTrackColor: Theme.of(dialogContext).dividerColor,
                      thumbColor: AppTheme.infoColor(dialogContext),
                      overlayColor: AppTheme.infoColor(dialogContext).withOpacity(0.2),
                    ),
                    child: Slider(
                      value: sliderValue.clamp(0.0, 100.0),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: '${sliderValue.toStringAsFixed(0)}%',
                      onChanged: (double value) {
                        setLocalState(() {
                          sliderValue = value;
                        });
                      },
                    ),
                  ),
                  if (currentExpectedPercentage > 0.0 || sliderValue > 0.0)
                    TextButton.icon(
                      onPressed: () {
                        setLocalState(() {
                          sliderValue = 0.0;
                        });
                      },
                      icon: Icon(Icons.refresh, size: 18, color: AppTheme.errorColor(dialogContext)),
                      label: Text(
                        'Reset to Time-Based',
                        style: GoogleFonts.urbanist(
                          color: AppTheme.errorColor(dialogContext),
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.urbanist(
                    color: AppTheme.textSecondary(dialogContext),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<BudgetBloc>().add(UpdateExpectedPercentage(sliderValue));
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Your pace has been saved!'),
                      backgroundColor: AppTheme.successColor(context),
                    ),
                  );
                },
                icon: const Icon(Icons.check, size: 20),
                label: Text(
                  'Save Pace',
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.infoColor(dialogContext),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

Widget _buildBulletPoint(BuildContext context, String text) {
  return Padding(
    padding: const EdgeInsets.only(left: 8, bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '•  ',
          style: GoogleFonts.urbanist(
            fontSize: 14,
            color: AppTheme.infoColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.urbanist(
              fontSize: 13,
              color: AppTheme.textSecondary(context),
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

void _showEditBudgetDialog(BuildContext context, double currentGoal) {
  final controller = TextEditingController(
    text: currentGoal.toStringAsFixed(0),
  );

  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppTheme.cardBackground(dialogContext),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        'Edit Monthly Budget',
        style: GoogleFonts.urbanist(
          fontWeight: FontWeight.bold,
          color: AppTheme.textPrimary(dialogContext),
        ),
      ),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: TextStyle(color: AppTheme.textPrimary(dialogContext)),
        decoration: InputDecoration(
          labelText: 'Monthly Goal',
          labelStyle: TextStyle(color: AppTheme.textSecondary(dialogContext)),
          prefixText: '\$ ',
          prefixStyle: TextStyle(color: AppTheme.textPrimary(dialogContext)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Theme.of(dialogContext).dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Theme.of(dialogContext).colorScheme.primary),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(
            'Cancel',
            style: GoogleFonts.urbanist(color: AppTheme.textSecondary(dialogContext)),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final newGoal = double.tryParse(controller.text);
            if (newGoal != null && newGoal > 0) {
              context.read<BudgetBloc>().add(UpdateBudgetGoal(newGoal));
              Navigator.pop(dialogContext);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter a valid amount greater than zero.'),
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.successColor(dialogContext),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          child: Text(
            'Save',
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}