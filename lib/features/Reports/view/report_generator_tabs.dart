import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/features/Reports/view/report_generator_widget.dart';

class ReportOverviewTab extends StatelessWidget {
  final DateTime selectedMonth;
  final bool isGenerating;
  final Map<String, dynamic>? reportMetrics;
  final String? lastGeneratedPath;
  final VoidCallback onSelectMonth;
  final VoidCallback onGenerateReport;
  final VoidCallback onShareReport;

  const ReportOverviewTab({
    super.key,
    required this.selectedMonth,
    required this.isGenerating,
    required this.reportMetrics,
    required this.lastGeneratedPath,
    required this.onSelectMonth,
    required this.onGenerateReport,
    required this.onShareReport,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: const ReportHeroCard(),
          ),
          const SizedBox(height: 20),
          ReportMonthSelector(
            selectedMonth: selectedMonth,
            onSelectMonth: onSelectMonth,
            isGenerating: isGenerating,
          ),
          const SizedBox(height: 24),
          if (reportMetrics != null) ...[
            ReportFinancialOverview(reportMetrics: reportMetrics!),
            const SizedBox(height: 20),
            ReportCategoryInsights(reportMetrics: reportMetrics!),
            const SizedBox(height: 24),
          ],
          ReportActionButtons(
            isGenerating: isGenerating,
            lastGeneratedPath: lastGeneratedPath,
            onGenerateReport: onGenerateReport,
            onShareReport: onShareReport,
          ),
          const SizedBox(height: 20),
          const ReportFeatures(),
          if (lastGeneratedPath != null) ...[
            const SizedBox(height: 20),
            ReportSuccessIndicator(lastGeneratedPath: lastGeneratedPath!),
          ],
        ],
      ),
    );
  }
}

class ReportPreviewTab extends StatelessWidget {
  final String? lastGeneratedPath;

  const ReportPreviewTab({
    super.key,
    required this.lastGeneratedPath,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (lastGeneratedPath == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark 
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.description_outlined, 
                size: 64, 
                color: AppTheme.textMuted(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No report generated yet',
              style: GoogleFonts.urbanist(
                fontSize: 16,
                color: AppTheme.textSecondary(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      color: isDark 
          ? const Color(0xFF0D0D0D)
          : Colors.grey[300],
      child: SfPdfViewer.file(
        File(lastGeneratedPath!),
        canShowScrollHead: true,
        canShowScrollStatus: true,
        enableDoubleTapZooming: true,
      ),
    );
  }
}