import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/currency_helper.dart';


// ============= HERO CARD =============

class ReportHeroCard extends StatelessWidget {
  const ReportHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A4D4D), const Color(0xFF0D3333)]
              : [const Color(0xFF2196F3), const Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.getElevatedShadow(context),
      ),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isDark ? 0.1 : 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.assessment_rounded, size: 56, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            'Financial Report',
            style: GoogleFonts.urbanist(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Comprehensive insights into your finances',
            style: GoogleFonts.urbanist(
              fontSize: 15,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ============= MONTH SELECTOR =============

class ReportMonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final VoidCallback onSelectMonth;
  final bool isGenerating;

  const ReportMonthSelector({
    super.key,
    required this.selectedMonth,
    required this.onSelectMonth,
    required this.isGenerating,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isGenerating ? null : onSelectMonth,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF5DDCC4), const Color(0xFF4AB8A6)]
                          : [const Color(0xFF2196F3), const Color(0xFF1976D2)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: AppTheme.getCardShadow(
                      context,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Report Period',
                        style: GoogleFonts.urbanist(
                          fontSize: 13,
                          color: AppTheme.textSecondary(context),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMMM yyyy').format(selectedMonth),
                        style: GoogleFonts.urbanist(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppTheme.textMuted(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============= FINANCIAL OVERVIEW =============

class ReportFinancialOverview extends StatelessWidget {
  final Map<String, dynamic> reportMetrics;

  const ReportFinancialOverview({
    super.key,
    required this.reportMetrics,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalIncome = reportMetrics['totalIncome'] as double;
    final totalExpenses = reportMetrics['totalExpenses'] as double;
    final netFlow = totalIncome - totalExpenses;
    final isPositive = netFlow >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPositive
              ? (isDark
                  ? [const Color(0xFF1A4D4D), const Color(0xFF0D3D3D)]
                  : [const Color(0xFF00BFA5), const Color(0xFF00897B)])
              : (isDark
                  ? [const Color(0xFF4D1A1A), const Color(0xFF3D0D0D)]
                  : [const Color(0xFFFF5252), const Color(0xFFE53935)]),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.getElevatedShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Financial Overview',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FutureBuilder<String>(
            future: CurrencyHelper.getCurrentSymbol(),
            builder: (context, snapshot) {
              final symbol = snapshot.data ?? '₹';
              
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _OverviewItem(label: 'Income', value: '$symbol${totalIncome.toStringAsFixed(0)}'),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _OverviewItem(label: 'Expenses', value: '$symbol${totalExpenses.toStringAsFixed(0)}'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.white.withOpacity(0.3), height: 1),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Net Flow',
                        style: GoogleFonts.urbanist(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${isPositive ? "+" : ""}$symbol${netFlow.abs().toStringAsFixed(0)}',
                        style: GoogleFonts.urbanist(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OverviewItem extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 13,
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ============= CATEGORY INSIGHTS =============

class ReportCategoryInsights extends StatelessWidget {
  final Map<String, dynamic> reportMetrics;

  const ReportCategoryInsights({
    super.key,
    required this.reportMetrics,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryExpenses = reportMetrics['categoryExpenses'] as Map<String, double>;

    if (categoryExpenses.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedCategories = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCategories = sortedCategories.take(3).toList();
    final totalExpenses = reportMetrics['totalExpenses'] as double;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(24),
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
                  color: AppTheme.warningColor(context).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.pie_chart_rounded, 
                  color: AppTheme.warningColor(context), 
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Top Spending Categories',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...topCategories.asMap().entries.map((entry) {
            final index = entry.key;
            final category = entry.value;
            final percentage = (category.value / totalExpenses) * 100;
            return Padding(
              padding: EdgeInsets.only(bottom: index < 2 ? 20.0 : 0),
              child: CategoryItem(
                name: category.key,
                amount: category.value,
                percentage: percentage,
                color: _getCategoryColor(index, isDark),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _getCategoryColor(int index, bool isDark) {
    final colorsLight = [
      const Color(0xFF2196F3),
      const Color(0xFF00BFA5),
      const Color(0xFFFFB300),
    ];
    final colorsDark = [
      const Color(0xFF7FA8E8),
      const Color(0xFF5DDCC4),
      const Color(0xFFFFB84D),
    ];
    return isDark 
        ? colorsDark[index % colorsDark.length]
        : colorsLight[index % colorsLight.length];
  }
}

class CategoryItem extends StatelessWidget {
  final String name;
  final double amount;
  final double percentage;
  final Color color;

  const CategoryItem({
    super.key,
    required this.name,
    required this.amount,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return FutureBuilder<String>(
      future: CurrencyHelper.getCurrentSymbol(),
      builder: (context, snapshot) {
        final symbol = snapshot.data ?? '₹';
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      name,
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ],
                ),
                Text(
                  '$symbol${amount.toStringAsFixed(0)}',
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 10,
                      backgroundColor: isDark 
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: GoogleFonts.urbanist(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textSecondary(context),
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ============= ACTION BUTTONS =============

class ReportActionButtons extends StatelessWidget {
  final bool isGenerating;
  final String? lastGeneratedPath;
  final VoidCallback onGenerateReport;
  final VoidCallback onShareReport;

  const ReportActionButtons({
    super.key,
    required this.isGenerating,
    required this.lastGeneratedPath,
    required this.onGenerateReport,
    required this.onShareReport,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: isGenerating ? null : onGenerateReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: isDark ? const Color(0xFF003D33) : Colors.white,
              elevation: 0,
              shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              disabledBackgroundColor: AppTheme.textMuted(context).withOpacity(0.3),
            ),
            child: isGenerating
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark ? const Color(0xFF003D33) : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Generating Report...',
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.picture_as_pdf_rounded, size: 22),
                      const SizedBox(width: 12),
                      Text(
                        'Generate PDF Report',
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: (lastGeneratedPath != null && !isGenerating) ? onShareReport : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(
                color: (lastGeneratedPath != null && !isGenerating)
                    ? Theme.of(context).colorScheme.primary
                    : AppTheme.textMuted(context).withOpacity(0.3),
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.share_rounded, size: 22),
                const SizedBox(width: 12),
                Text(
                  'Share Report',
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============= REPORT FEATURES =============

class ReportFeatures extends StatelessWidget {
  const ReportFeatures({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(24),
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
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF6B4BA8), const Color(0xFF553D82)]
                        : [const Color(0xFF9C27B0), const Color(0xFF7B1FA2)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'What\'s Included',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FeatureItem(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Budget Overview',
            description: 'Monthly goals, spending, and balance analysis',
            color: AppTheme.successColor(context),
          ),
          const SizedBox(height: 16),
          Divider(color: AppTheme.textMuted(context).withOpacity(0.2), height: 1),
          const SizedBox(height: 16),
          FeatureItem(
            icon: Icons.receipt_long_rounded,
            title: 'Transaction Details',
            description: 'Complete list of all income and expenses',
            color: AppTheme.infoColor(context),
          ),
          const SizedBox(height: 16),
          Divider(color: AppTheme.textMuted(context).withOpacity(0.2), height: 1),
          const SizedBox(height: 16),
          FeatureItem(
            icon: Icons.pie_chart_rounded,
            title: 'Category Breakdown',
            description: 'Visual insights into spending patterns',
            color: AppTheme.warningColor(context),
          ),
        ],
      ),
    );
  }
}

class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const FeatureItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 24, color: color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  color: AppTheme.textSecondary(context),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============= SUCCESS INDICATOR =============

class ReportSuccessIndicator extends StatelessWidget {
  final String lastGeneratedPath;

  const ReportSuccessIndicator({
    super.key,
    required this.lastGeneratedPath,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successColor = AppTheme.successColor(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  successColor.withOpacity(0.15),
                  successColor.withOpacity(0.08),
                ]
              : [
                  successColor.withOpacity(0.1),
                  successColor.withOpacity(0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: successColor.withOpacity(isDark ? 0.4 : 0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: successColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: AppTheme.getCardShadow(context, color: successColor),
            ),
            child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report Ready! 🎉',
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.bold,
                    color: successColor,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lastGeneratedPath.split('/').last,
                  style: GoogleFonts.urbanist(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.arrow_forward_rounded, color: successColor, size: 20),
          ),
        ],
      ),
    );
  }
}