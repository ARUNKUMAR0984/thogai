import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';
import 'package:thogai/core/utils/currency_helper.dart';
import 'package:thogai/core/utils/pdf_helper.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/features/Reports/view/report_generator_ad.dart';
import 'package:thogai/features/Reports/view/report_generator_data.dart';
import 'package:thogai/features/Reports/view/report_generator_tabs.dart';
import 'package:thogai/repository/transaction_repository.dart';
import 'package:thogai/repository/budget_repository.dart';

class ReportGeneratorScreen extends StatefulWidget {
  const ReportGeneratorScreen({super.key});

  @override
  State<ReportGeneratorScreen> createState() => _ReportGeneratorScreenState();
}

class _ReportGeneratorScreenState extends State<ReportGeneratorScreen>
    with SingleTickerProviderStateMixin {
  // Services
  late final ReportGeneratorAdService _adService;
  late final ReportGeneratorDataService _dataService;
  
  // Controllers
  late TabController _tabController;

  // State variables
  DateTime _selectedMonth = DateTime.now();
  bool _isGenerating = false;
  String? _lastGeneratedPath;
  bool _showPreview = false;
  Map<String, dynamic>? _reportMetrics;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Initialize services
    _adService = ReportGeneratorAdService(
      onAdStateChanged: () => setState(() {}),
    );
    _dataService = ReportGeneratorDataService();
    
    // Load initial data
    _loadMetrics();
    _adService.initializeAds();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _adService.dispose();
    super.dispose();
  }

  // ============= DATA OPERATIONS =============

  Future<void> _loadMetrics() async {
    final metrics = await _dataService.loadMetrics(_selectedMonth);
    setState(() => _reportMetrics = metrics);
  }

  Future<void> _selectMonth() async {
    final picked = await _dataService.selectMonth(context, _selectedMonth);
    
    if (picked != null && picked != _selectedMonth) {
      setState(() {
        _selectedMonth = picked;
        _lastGeneratedPath = null;
        _showPreview = false;
      });
      await _loadMetrics();
    }
  }

  Future<void> _generateReport() async {
    // Prevent multiple simultaneous generations
    if (_isGenerating) return;

    setState(() => _isGenerating = true);

    try {
      // ✅ STEP 1: Show rewarded ad and wait for user to complete it
      debugPrint("📺 Showing rewarded ad before report generation...");
      
      final adCompleted = await _adService.showRewardedAdForReport(context);
      
      debugPrint("Ad completion result: $adCompleted");
      
      // ✅ STEP 2: Check if ad was successfully watched
      if (!adCompleted) {
        // User cancelled, dismissed without watching, or ad failed
        setState(() => _isGenerating = false);
        
        if (mounted) {
          _showWarningSnackBar('Report generation cancelled');
        }
        return;
      }

      // ✅ STEP 3: Ad was successfully watched - proceed with PDF generation
      debugPrint("✅ Ad completed successfully! Generating report...");
      
      if (mounted) {
        _showSuccessSnackBar(
          'Generating your report...',
          isSpecial: true,
        );
      }

      // ✅ STEP 4: Generate the actual PDF report
      final path = await _dataService.generateReport(_selectedMonth);

      // ✅ STEP 5: Update UI with generated report
      if (mounted) {
        setState(() {
          _lastGeneratedPath = path;
          _isGenerating = false;
          _showPreview = true;
        });

        _showSuccessSnackBar(
          'Report generated successfully!',
          actionLabel: 'Share',
          onAction: _shareReport,
        );
        
        // Automatically switch to preview tab
        _tabController.animateTo(1);
      }
    } catch (e) {
      debugPrint("❌ Error in report generation: $e");
      
      if (mounted) {
        setState(() => _isGenerating = false);
        _showErrorSnackBar('Error generating report: ${e.toString()}');
      }
    }
  }

  Future<void> _shareReport() async {
    if (_lastGeneratedPath == null) {
      _showWarningSnackBar('Please generate a report first');
      return;
    }

    try {
      await _dataService.shareReport(_lastGeneratedPath!, _selectedMonth);
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error sharing: ${e.toString()}');
      }
    }
  }

  Future<void> _deleteReport() async {
    if (_lastGeneratedPath == null) return;

    final result = await _dataService.showDeleteConfirmation(context);

    if (result == true) {
      try {
        await _dataService.deleteReport(_lastGeneratedPath!);
        setState(() {
          _lastGeneratedPath = null;
          _showPreview = false;
          // Switch back to overview tab
          _tabController.animateTo(0);
        });
        
        if (mounted) {
          _showSuccessSnackBar('Report deleted successfully');
        }
      } catch (e) {
        if (mounted) {
          _showErrorSnackBar('Error deleting report');
        }
      }
    }
  }

  // ============= UI HELPERS =============

  void _showSuccessSnackBar(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    bool isSpecial = false,
  }) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSpecial ? Icons.star_rounded : Icons.check_circle,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: isSpecial 
            ? AppTheme.warningColor(context)
            : AppTheme.successColor(context),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }

  void _showWarningSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.warningColor(context),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.errorColor(context),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ============= BUILD METHOD =============

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Report Generator',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary(context),
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary(context)),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: _lastGeneratedPath != null
            ? TabBar(
                controller: _tabController,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: AppTheme.textSecondary(context),
                indicatorColor: Theme.of(context).colorScheme.primary,
                indicatorWeight: 3,
                labelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(icon: Icon(Icons.analytics_rounded), text: 'Overview'),
                  Tab(icon: Icon(Icons.preview_rounded), text: 'Preview'),
                ],
              )
            : null,
        actions: [
          if (_lastGeneratedPath != null)
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.getCardShadow(context),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.delete_outline, 
                  color: AppTheme.errorColor(context),
                ),
                onPressed: _deleteReport,
                tooltip: 'Delete Report',
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _lastGeneratedPath != null
                ? TabBarView(
                    controller: _tabController,
                    children: [
                      ReportOverviewTab(
                        selectedMonth: _selectedMonth,
                        isGenerating: _isGenerating,
                        reportMetrics: _reportMetrics,
                        lastGeneratedPath: _lastGeneratedPath,
                        onSelectMonth: _selectMonth,
                        onGenerateReport: _generateReport,
                        onShareReport: _shareReport,
                      ),
                      ReportPreviewTab(lastGeneratedPath: _lastGeneratedPath),
                    ],
                  )
                : ReportOverviewTab(
                    selectedMonth: _selectedMonth,
                    isGenerating: _isGenerating,
                    reportMetrics: _reportMetrics,
                    lastGeneratedPath: _lastGeneratedPath,
                    onSelectMonth: _selectMonth,
                    onGenerateReport: _generateReport,
                    onShareReport: _shareReport,
                  ),
          ),
          // Banner Ad at bottom
          if (_adService.isBannerAdLoaded)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                boxShadow: [
                  BoxShadow(
                    color: isDark 
                        ? Colors.black.withOpacity(0.3)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: _adService.buildBannerAdWidget(),
              ),
            ),
        ],
      ),
    );
  }
}