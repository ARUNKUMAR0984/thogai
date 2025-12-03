import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:thogai/core/utils/currency_helper.dart';
import 'package:thogai/models/transaction_model.dart';
import 'package:thogai/repository/budget_repository.dart';
import 'package:thogai/repository/transaction_repository.dart';

class PdfReportGenerator {
  final TransactionRepository _transactionRepository = TransactionRepository();
  final BudgetRepository _budgetRepository = BudgetRepository();

  // Brand Colors
  static final PdfColor primaryBlue = PdfColor(33, 150, 243);
  static final PdfColor accentGreen = PdfColor(0, 191, 165);
  static final PdfColor accentRed = PdfColor(255, 82, 82);
  static final PdfColor accentOrange = PdfColor(255, 152, 0);
  static final PdfColor darkGray = PdfColor(66, 66, 66);
  static final PdfColor lightGray = PdfColor(245, 245, 245);
  static final PdfColor mediumGray = PdfColor(158, 158, 158);
  static final PdfColor white = PdfColor(255, 255, 255);

  // Layout Constants
  static const double pageMargin = 20.0;
  static const double cardPadding = 15.0;
  static const double sectionSpacing = 20.0;
  static const double contentSpacing = 20.0;
  static const double labelValueGap = 10.0;

  Future<String> generateMonthlyReport({required DateTime month}) async {
    final now = DateTime.now();
    final isCurrentMonth = month.year == now.year && month.month == now.month;

    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final transactions = _transactionRepository.getTransactionsByDateRange(
      startDate: startOfMonth.subtract(const Duration(seconds: 1)),
      endDate: endOfMonth.add(const Duration(seconds: 1)),
    );

    // Budget data
    final currentBudget = isCurrentMonth ? _budgetRepository.getBudget() : null;
    final currentExpenses = isCurrentMonth ? _budgetRepository.getCurrentMonthExpenses() : 0.0;
    final remainingBudget = isCurrentMonth ? _budgetRepository.getRemainingBudget() : 0.0;
    final currencySymbol = await CurrencyHelper.getSafeCurrentSymbol();

    // Calculate metrics
    final metrics = _calculateMetrics(transactions, month);

    final PdfDocument document = PdfDocument();
    PdfPage page = document.pages.add();
    final Size pageSize = page.getClientSize();

    double yPosition = pageMargin;

    // Draw header
    yPosition = await _drawModernHeader(page.graphics, pageSize, month);
    yPosition += sectionSpacing;

    // Draw executive summary
    yPosition = _drawExecutiveSummary(
      page.graphics,
      pageSize,
      yPosition,
      metrics,
      currencySymbol,
    );
    yPosition += sectionSpacing;

    // Draw budget progress (current month only)
    if (isCurrentMonth) {
      yPosition = _drawBudgetProgress(
        page.graphics,
        pageSize,
        yPosition,
        currentBudget?.monthlyGoal,
        currentExpenses,
        remainingBudget,
        currencySymbol,
      );
      yPosition += sectionSpacing;
    }

    // Draw spending insights
    if (transactions.where((t) => t.isExpense).isNotEmpty) {
      yPosition = _drawSpendingInsights(
        page.graphics,
        pageSize,
        yPosition,
        metrics,
        currencySymbol,
        transactions,
      );
      yPosition += sectionSpacing;
    }

    // Check page break
    if (yPosition > pageSize.height - 300) {
      page = document.pages.add();
      yPosition = pageMargin;
    }

    // Draw category breakdown
    if (metrics.categoryExpenses.isNotEmpty) {
      yPosition = _drawCategoryBreakdown(
        page.graphics,
        pageSize,
        yPosition,
        metrics,
        currencySymbol,
      );
      yPosition += sectionSpacing;
    }

    // Check page break
    if (yPosition > pageSize.height - 250) {
      page = document.pages.add();
      yPosition = pageMargin;
    }

    // Draw daily spending trend
   

    // Check page break
    if (yPosition > pageSize.height - 250) {
      page = document.pages.add();
      yPosition = pageMargin;
    }

    // Draw transactions table
    _drawTransactionsTable(
      document,
      page,
      yPosition,
      transactions,
      currencySymbol,
    );

    // Add footer to all pages
    _addFooterToAllPages(document, month);

    // Save document
    final List<int> bytes = await document.save();
    document.dispose();

    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'Thogai_Report_${DateFormat('yyyy_MM').format(month)}.pdf';
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes);

    return file.path;
  }

  ReportMetrics _calculateMetrics(List<TransactionModel> transactions, DateTime month) {
    final expenses = transactions.where((t) => t.isExpense).toList();
    final income = transactions.where((t) => !t.isExpense).toList();
    
    final totalExpenses = expenses.fold(0.0, (sum, t) => sum + t.amount);
    final totalIncome = income.fold(0.0, (sum, t) => sum + t.amount);
    final netFlow = totalIncome - totalExpenses;

    final Map<String, double> categoryExpenses = {};
    for (var tx in expenses) {
      categoryExpenses[tx.category] = (categoryExpenses[tx.category] ?? 0) + tx.amount;
    }

    return ReportMetrics(
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      netFlow: netFlow,
      categoryExpenses: categoryExpenses,
    );
  }

  Future<double> _drawModernHeader(PdfGraphics graphics, Size pageSize, DateTime month) async {
    const double headerHeight = 100.0;
    
    // Draw gradient header background
    graphics.drawRectangle(
      brush: PdfSolidBrush(primaryBlue),
      bounds: Rect.fromLTWH(0, 0, pageSize.width, headerHeight),
    );

    // Logo setup
    const double logoSize = 45.0;
    const double logoX = pageMargin + 10;
    const double logoY = 25.0;

    // Load PNG asset
    final ByteData imageData = await rootBundle.load('assets/icons/app_icon.png');
    final Uint8List imageBytes = imageData.buffer.asUint8List();
    final PdfBitmap appLogo = PdfBitmap(imageBytes);

    // Draw white circle background
    graphics.drawEllipse(
      Rect.fromLTWH(logoX, logoY, logoSize, logoSize),
      brush: PdfSolidBrush(white),
    );

    // Save graphics state
    graphics.save();

    // Create circular clipping path
    final clipPath = PdfPath();
    clipPath.addEllipse(Rect.fromLTWH(logoX + 5, logoY + 5, logoSize - 10, logoSize - 10));
    graphics.setClip(path: clipPath);

    // Draw the logo image (now clipped to circle)
    graphics.drawImage(
      appLogo,
      Rect.fromLTWH(logoX + 5, logoY + 5, logoSize - 10, logoSize - 10),
    );

    // Restore graphics state
    graphics.restore();

    // App name and tagline
    const double textX = logoX + logoSize + 15;
    const double nameY = 30.0;
    
    final appNameFont = PdfStandardFont(PdfFontFamily.helvetica, 20, style: PdfFontStyle.bold);
    graphics.drawString(
      'Thogai',
      appNameFont,
      brush: PdfSolidBrush(white),
      bounds: Rect.fromLTWH(textX, nameY, 200, 25),
    );

    final taglineFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
    graphics.drawString(
      'Budget Management Made Simple',
      taglineFont,
      brush: PdfSolidBrush(PdfColor(255, 255, 255, 200)),
      bounds: Rect.fromLTWH(textX, nameY + 25, 200, 15),
    );

    // Report info (right side)
    const double rightColumnWidth = 200.0;
    final rightColumnX = pageSize.width - rightColumnWidth - pageMargin;
    
    final titleFont = PdfStandardFont(PdfFontFamily.helvetica, 16, style: PdfFontStyle.bold);
    final dateFont = PdfStandardFont(PdfFontFamily.helvetica, 12);
    final metaFont = PdfStandardFont(PdfFontFamily.helvetica, 8);

    final monthName = DateFormat('MMMM yyyy').format(month);
    final generatedDate = 'Generated on ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}';

    graphics.drawString(
      'Monthly Report',
      titleFont,
      brush: PdfSolidBrush(white),
      bounds: Rect.fromLTWH(rightColumnX, nameY, rightColumnWidth, 20),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );

    graphics.drawString(
      monthName,
      dateFont,
      brush: PdfSolidBrush(PdfColor(255, 255, 255, 220)),
      bounds: Rect.fromLTWH(rightColumnX, nameY + 22, rightColumnWidth, 15),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );

    graphics.drawString(
      generatedDate,
      metaFont,
      brush: PdfSolidBrush(PdfColor(255, 255, 255, 180)),
      bounds: Rect.fromLTWH(rightColumnX, nameY + 42, rightColumnWidth, 10),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );

    return headerHeight + pageMargin;
  }

  double _drawExecutiveSummary(
    PdfGraphics graphics,
    Size pageSize,
    double yPosition,
    ReportMetrics metrics,
    String currencySymbol,
  ) {
    const double cardHeight = 140.0;
    final bool isPositive = metrics.netFlow >= 0;

    _drawCard(graphics, pageSize, yPosition, cardHeight);

    final headerY = yPosition + cardPadding;
    _drawCardHeader(graphics, pageSize, headerY, '📊 Executive Summary');

    double contentY = headerY + 45;
    final labelFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
    final valueFont = PdfStandardFont(PdfFontFamily.helvetica, 11, style: PdfFontStyle.bold);

    _drawLabelValueRow(
      graphics,
      pageSize,
      contentY,
      'Total Income',
      '$currencySymbol ${_formatAmount(metrics.totalIncome)}',
      labelFont,
      valueFont,
      labelColor: mediumGray,
      valueColor: accentGreen,
    );
    contentY += contentSpacing;

    _drawLabelValueRow(
      graphics,
      pageSize,
      contentY,
      'Total Expenses',
      '$currencySymbol ${_formatAmount(metrics.totalExpenses)}',
      labelFont,
      valueFont,
      labelColor: mediumGray,
      valueColor: accentRed,
    );
    contentY += contentSpacing + 5;

    // Net Flow highlight
    const double boxHeight = 28.0;
    const double boxPadding = 10.0;
    final boxWidth = pageSize.width - (2 * pageMargin) - (2 * cardPadding);
    
    graphics.drawRectangle(
      brush: PdfSolidBrush(isPositive ? accentGreen : accentRed),
      bounds: Rect.fromLTWH(pageMargin + cardPadding, contentY, boxWidth, boxHeight),
    );

    final netFlowFont = PdfStandardFont(PdfFontFamily.helvetica, 12, style: PdfFontStyle.bold);
    
    graphics.drawString(
      'Net Flow',
      valueFont,
      brush: PdfSolidBrush(white),
      bounds: Rect.fromLTWH(pageMargin + cardPadding + boxPadding, contentY + 6, 100, 15),
    );

    graphics.drawString(
      '${isPositive ? '+' : ''}$currencySymbol ${_formatAmount(metrics.netFlow)}',
      netFlowFont,
      brush: PdfSolidBrush(white),
      bounds: Rect.fromLTWH(
        pageMargin + cardPadding,
        contentY + 6,
        boxWidth - boxPadding,
        15,
      ),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );

    return yPosition + cardHeight;
  }

  double _drawBudgetProgress(
    PdfGraphics graphics,
    Size pageSize,
    double yPosition,
    double? monthlyGoal,
    double expenses,
    double remaining,
    String currencySymbol,
  ) {
    final bool hasGoal = monthlyGoal != null && monthlyGoal > 0;
    final double cardHeight = hasGoal ? 130.0 : 90.0;

    _drawCard(graphics, pageSize, yPosition, cardHeight);

    final headerY = yPosition + cardPadding;
    _drawCardHeader(graphics, pageSize, headerY, '🎯 Budget Status (Current Month)');

    double contentY = headerY + 45;
    final labelFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
    final valueFont = PdfStandardFont(PdfFontFamily.helvetica, 11, style: PdfFontStyle.bold);

    _drawLabelValueRow(
      graphics,
      pageSize,
      contentY,
      'Monthly Budget Goal',
      hasGoal ? '$currencySymbol ${_formatAmount(monthlyGoal!)}' : 'Not Set',
      labelFont,
      valueFont,
      labelColor: mediumGray,
      valueColor: darkGray,
    );
    contentY += contentSpacing + 5;

    if (hasGoal) {
      final double percentage = (expenses / monthlyGoal).clamp(0.0, 1.0);
      final double barWidth = pageSize.width - (2 * pageMargin) - (2 * cardPadding);
      final double barHeight = 12.0;
      final double progressWidth = barWidth * percentage;

      graphics.drawRectangle(
        brush: PdfSolidBrush(lightGray),
        bounds: Rect.fromLTWH(pageMargin + cardPadding, contentY, barWidth, barHeight),
      );

      final progressColor = percentage > 0.9 ? accentRed : accentGreen;
      graphics.drawRectangle(
        brush: PdfSolidBrush(progressColor),
        bounds: Rect.fromLTWH(pageMargin + cardPadding, contentY, progressWidth, barHeight),
      );

      contentY += barHeight + 8;

      final percentFont = PdfStandardFont(PdfFontFamily.helvetica, 9, style: PdfFontStyle.bold);
      
      graphics.drawString(
        '${(percentage * 100).toStringAsFixed(1)}% Used',
        percentFont,
        brush: PdfSolidBrush(darkGray),
        bounds: Rect.fromLTWH(pageMargin + cardPadding, contentY, 150, 12),
      );

      graphics.drawString(
        '$currencySymbol ${_formatAmount(remaining)} Remaining',
        percentFont,
        brush: PdfSolidBrush(remaining >= 0 ? accentGreen : accentRed),
        bounds: Rect.fromLTWH(
          pageSize.width - pageMargin - cardPadding - 150,
          contentY,
          150,
          12,
        ),
        format: PdfStringFormat(alignment: PdfTextAlignment.right),
      );
    }

    return yPosition + cardHeight;
  }

  double _drawSpendingInsights(
    PdfGraphics graphics,
    Size pageSize,
    double yPosition,
    ReportMetrics metrics,
    String currencySymbol,
    List<TransactionModel> transactions,
  ) {
    const double cardHeight = 140.0;

    _drawCard(graphics, pageSize, yPosition, cardHeight);

    final headerY = yPosition + cardPadding;
    _drawCardHeader(graphics, pageSize, headerY, '💡 Spending Insights');

    double contentY = headerY + 45;
    final labelFont = PdfStandardFont(PdfFontFamily.helvetica, 9);
    final valueFont = PdfStandardFont(PdfFontFamily.helvetica, 10, style: PdfFontStyle.bold);

    // Calculate insights
    final expenses = transactions.where((t) => t.isExpense).toList();
    final daysInMonth = DateTime(transactions.first.date.year, transactions.first.date.month + 1, 0).day;
    final avgDaily = expenses.isEmpty ? 0.0 : metrics.totalExpenses / daysInMonth;
    final largestExpense = expenses.isEmpty ? 0.0 : expenses.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
    final transactionCount = expenses.length;
    final avgTransaction = expenses.isEmpty ? 0.0 : metrics.totalExpenses / transactionCount;

    // Calculate column width for perfect alignment
    final cardWidth = pageSize.width - (2 * pageMargin) - (2 * cardPadding);
    final columnWidth = (cardWidth - 20) / 2; // 20px gap between columns

    // Row 1
    _drawInsightItem(
      graphics,
      contentY,
      pageMargin + cardPadding,
      columnWidth,
      'Average Daily Spend',
      '$currencySymbol ${_formatAmount(avgDaily)}',
      labelFont,
      valueFont,
    );
    _drawInsightItem(
      graphics,
      contentY,
      pageMargin + cardPadding + columnWidth + 20,
      columnWidth,
      'Largest Expense',
      '$currencySymbol ${_formatAmount(largestExpense)}',
      labelFont,
      valueFont,
    );
    
    contentY += 35;

    // Row 2
    _drawInsightItem(
      graphics,
      contentY,
      pageMargin + cardPadding,
      columnWidth,
      'Total Transactions',
      '$transactionCount',
      labelFont,
      valueFont,
    );
    _drawInsightItem(
      graphics,
      contentY,
      pageMargin + cardPadding + columnWidth + 20,
      columnWidth,
      'Avg Transaction',
      '$currencySymbol ${_formatAmount(avgTransaction)}',
      labelFont,
      valueFont,
    );

    return yPosition + cardHeight;
  }

  void _drawInsightItem(
    PdfGraphics graphics,
    double yPosition,
    double xPosition,
    double width,
    String label,
    String value,
    PdfFont labelFont,
    PdfFont valueFont,
  ) {
    graphics.drawString(
      label,
      labelFont,
      brush: PdfSolidBrush(mediumGray),
      bounds: Rect.fromLTWH(xPosition, yPosition, width, 12),
    );

    graphics.drawString(
      value,
      valueFont,
      brush: PdfSolidBrush(darkGray),
      bounds: Rect.fromLTWH(xPosition, yPosition + 14, width, 15),
    );
  }

  double _drawCategoryBreakdown(
    PdfGraphics graphics,
    Size pageSize,
    double yPosition,
    ReportMetrics metrics,
    String currencySymbol,
  ) {
    final sortedCategories = metrics.categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCategories = sortedCategories.take(5).toList();

    const double rowHeight = 40.0;
    final double cardHeight = 60.0 + (topCategories.length * rowHeight);

    _drawCard(graphics, pageSize, yPosition, cardHeight);

    final headerY = yPosition + cardPadding;
    _drawCardHeader(graphics, pageSize, headerY, '📈 Top Spending Categories');

    double contentY = headerY + 45;
    
    final categoryFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
    final amountFont = PdfStandardFont(PdfFontFamily.helvetica, 10, style: PdfFontStyle.bold);

    final categoryColors = [
      primaryBlue,
      accentGreen,
      accentOrange,
      PdfColor(156, 39, 176),
      PdfColor(255, 87, 34),
    ];

    const double indicatorWidth = 4.0;
    const double nameWidth = 150.0;
    const double amountWidth = 100.0;
    const double percentWidth = 60.0;
    const double barWidth = 60.0;

    for (int i = 0; i < topCategories.length; i++) {
      final entry = topCategories[i];
      final percentage = (entry.value / metrics.totalExpenses) * 100;
      final color = categoryColors[i % categoryColors.length];

      double xPos = pageMargin + cardPadding;

      graphics.drawRectangle(
        brush: PdfSolidBrush(color),
        bounds: Rect.fromLTWH(xPos, contentY + 3, indicatorWidth, 14),
      );
      xPos += indicatorWidth + 8;

      graphics.drawString(
        entry.key,
        categoryFont,
        brush: PdfSolidBrush(darkGray),
        bounds: Rect.fromLTWH(xPos, contentY, nameWidth, 15),
      );

      final rightX = pageSize.width - pageMargin - cardPadding;
      
      graphics.drawString(
        '${percentage.toStringAsFixed(1)}%',
        amountFont,
        brush: PdfSolidBrush(mediumGray),
        bounds: Rect.fromLTWH(rightX - percentWidth, contentY, percentWidth, 15),
        format: PdfStringFormat(alignment: PdfTextAlignment.right),
      );

      graphics.drawString(
        '$currencySymbol ${_formatAmount(entry.value)}',
        amountFont,
        brush: PdfSolidBrush(darkGray),
        bounds: Rect.fromLTWH(rightX - percentWidth - amountWidth, contentY, amountWidth, 15),
        format: PdfStringFormat(alignment: PdfTextAlignment.right),
      );

      final barY = contentY + 20;
      final miniProgressWidth = barWidth * (percentage / 100);

      graphics.drawRectangle(
        brush: PdfSolidBrush(lightGray),
        bounds: Rect.fromLTWH(rightX - percentWidth - amountWidth, barY, barWidth, 4),
      );

      graphics.drawRectangle(
        brush: PdfSolidBrush(color),
        bounds: Rect.fromLTWH(rightX - percentWidth - amountWidth, barY, miniProgressWidth, 4),
      );

      contentY += rowHeight;
    }

    return yPosition + cardHeight;
  }

  double _drawDailyTrend(
    PdfGraphics graphics,
    Size pageSize,
    double yPosition,
    List<TransactionModel> transactions,
    String currencySymbol,
    DateTime month,
  ) {
    const double cardHeight = 150.0;

    _drawCard(graphics, pageSize, yPosition, cardHeight);

    final headerY = yPosition + cardPadding;
    _drawCardHeader(graphics, pageSize, headerY, '📅 Daily Spending Trend');

    // Group expenses by day
    final expenses = transactions.where((t) => t.isExpense).toList();
    final Map<int, double> dailyExpenses = {};
    
    for (var tx in expenses) {
      final day = tx.date.day;
      dailyExpenses[day] = (dailyExpenses[day] ?? 0) + tx.amount;
    }

    if (dailyExpenses.isEmpty) {
      final noDataFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
      graphics.drawString(
        'No expense data available',
        noDataFont,
        brush: PdfSolidBrush(mediumGray),
        bounds: Rect.fromLTWH(pageMargin + cardPadding, yPosition + headerY + 20, 200, 15),
      );
      return yPosition + cardHeight;
    }

    // Chart parameters with proper alignment
    const double chartTopMargin = 50.0;
    const double chartHeight = 50.0;
    const double chartBottomMargin = 25.0;
    final double chartWidth = pageSize.width - (2 * pageMargin) - (2 * cardPadding);
    final double chartX = pageMargin + cardPadding;
    final double chartY = yPosition + headerY + chartTopMargin;
    
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final maxExpense = dailyExpenses.values.reduce((a, b) => a > b ? a : b);
    final barWidth = chartWidth / daysInMonth;

    // Draw bars
    for (int day = 1; day <= daysInMonth; day++) {
      final amount = dailyExpenses[day] ?? 0;
      if (amount > 0) {
        final barHeight = (amount / maxExpense) * chartHeight;
        final barX = chartX + ((day - 1) * barWidth);
        
        graphics.drawRectangle(
          brush: PdfSolidBrush(primaryBlue),
          bounds: Rect.fromLTWH(
            barX + (barWidth * 0.2), // Add padding between bars
            chartY + chartHeight - barHeight,
            barWidth * 0.6, // Bar takes 60% of allocated width
            barHeight,
          ),
        );
      }
    }

    // Draw X-axis
    graphics.drawLine(
      PdfPen(mediumGray, width: 1),
      Offset(chartX, chartY + chartHeight),
      Offset(chartX + chartWidth, chartY + chartHeight),
    );

    // Draw Y-axis
    graphics.drawLine(
      PdfPen(mediumGray, width: 1),
      Offset(chartX, chartY),
      Offset(chartX, chartY + chartHeight),
    );

    // Add labels
    final labelFont = PdfStandardFont(PdfFontFamily.helvetica, 7);
    
    // Max value label
    graphics.drawString(
      '$currencySymbol${_formatAmount(maxExpense)}',
      labelFont,
      brush: PdfSolidBrush(mediumGray),
      bounds: Rect.fromLTWH(chartX - 40, chartY - 5, 35, 10),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );

    // Min value label
    graphics.drawString(
      '0',
      labelFont,
      brush: PdfSolidBrush(mediumGray),
      bounds: Rect.fromLTWH(chartX - 40, chartY + chartHeight - 5, 35, 10),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );

    // Day labels
    graphics.drawString(
      '1',
      labelFont,
      brush: PdfSolidBrush(mediumGray),
      bounds: Rect.fromLTWH(chartX, chartY + chartHeight + 3, 20, 10),
    );

    graphics.drawString(
      '$daysInMonth',
      labelFont,
      brush: PdfSolidBrush(mediumGray),
      bounds: Rect.fromLTWH(chartX + chartWidth - 15, chartY + chartHeight + 3, 20, 10),
    );

    return yPosition + cardHeight;
  }

  void _drawTransactionsTable(
    PdfDocument document,
    PdfPage page,
    double yPosition,
    List<TransactionModel> transactions,
    String currencySymbol,
  ) {
    final pageSize = page.getClientSize();
    
    final headerFont = PdfStandardFont(PdfFontFamily.helvetica, 14, style: PdfFontStyle.bold);
    page.graphics.drawString(
      '📝 Transaction History',
      headerFont,
      brush: PdfSolidBrush(darkGray),
      bounds: Rect.fromLTWH(pageMargin, yPosition, pageSize.width, 20),
    );

    yPosition += 35;

    final grid = PdfGrid();
    grid.columns.add(count: 4);

    grid.columns[0].width = 75;
    grid.columns[1].width = 110;
    grid.columns[2].width = 220;
    grid.columns[3].width = 85;

    final header = grid.headers.add(1)[0];
    header.cells[0].value = 'Date';
    header.cells[1].value = 'Category';
    header.cells[2].value = 'Title';
    header.cells[3].value = 'Amount';

    final tableHeaderFont = PdfStandardFont(PdfFontFamily.helvetica, 10, style: PdfFontStyle.bold);
    final tableCellFont = PdfStandardFont(PdfFontFamily.helvetica, 9);

    for (int i = 0; i < header.cells.count; i++) {
      header.cells[i].style = PdfGridCellStyle(
        backgroundBrush: PdfSolidBrush(primaryBlue),
        cellPadding: PdfPaddings(bottom: 8, top: 8, left: 8, right: 8),
        textBrush: PdfSolidBrush(white),
        font: tableHeaderFont,
      );
    }

    for (int index = 0; index < transactions.length; index++) {
      final tx = transactions[index];
      final row = grid.rows.add();

      row.cells[0].value = DateFormat('dd MMM').format(tx.date);
      row.cells[1].value = tx.category;
      row.cells[2].value = tx.title;
      row.cells[3].value = '${tx.isExpense ? '-' : '+'}$currencySymbol ${_formatAmount(tx.amount)}';

      final rowColor = index % 2 == 0 ? white : lightGray;
      final amountColor = tx.isExpense ? accentRed : accentGreen;

      for (int i = 0; i < 3; i++) {
        row.cells[i].style = PdfGridCellStyle(
          font: tableCellFont,
          cellPadding: PdfPaddings(bottom: 6, top: 6, left: 8, right: 8),
          backgroundBrush: PdfSolidBrush(rowColor),
          textBrush: PdfSolidBrush(darkGray),
        );
      }

      row.cells[3].style = PdfGridCellStyle(
        textBrush: PdfSolidBrush(amountColor),
        font: PdfStandardFont(PdfFontFamily.helvetica, 9, style: PdfFontStyle.bold),
        cellPadding: PdfPaddings(bottom: 6, top: 6, left: 8, right: 8),
        backgroundBrush: PdfSolidBrush(rowColor),
      );
      row.cells[3].stringFormat = PdfStringFormat(alignment: PdfTextAlignment.right);
    }

    grid.style = PdfGridStyle(
      borderOverlapStyle: PdfBorderOverlapStyle.inside,
      cellPadding: PdfPaddings(left: 5, right: 5, top: 5, bottom: 5),
    );

    grid.draw(page: page, bounds: Rect.fromLTWH(pageMargin, yPosition, 0, 0));
  }

  void _addFooterToAllPages(PdfDocument document, DateTime month) {
    final footerFont = PdfStandardFont(PdfFontFamily.helvetica, 8);

    for (int i = 0; i < document.pages.count; i++) {
      final page = document.pages[i];
      final pageSize = page.getClientSize();
      final footerY = pageSize.height - 40;

      // Divider line
      page.graphics.drawLine(
        PdfPen(lightGray, width: 1),
        Offset(pageMargin, footerY),
        Offset(pageSize.width - pageMargin, footerY),
      );

      // Footer text (left)
      page.graphics.drawString(
        'Thogai - The Budget Tracker',
        footerFont,
        brush: PdfSolidBrush(mediumGray),
        bounds: Rect.fromLTWH(pageMargin, footerY + 5, pageSize.width / 2, 15),
      );

      // Page number (right)
      page.graphics.drawString(
        'Page ${i + 1} of ${document.pages.count}',
        footerFont,
        brush: PdfSolidBrush(mediumGray),
        bounds: Rect.fromLTWH(pageSize.width / 2 - pageMargin, footerY + 5, pageSize.width / 2, 15),
        format: PdfStringFormat(alignment: PdfTextAlignment.right),
      );

      // Confidential notice (center)
      page.graphics.drawString(
        'Confidential Financial Report',
        footerFont,
        brush: PdfSolidBrush(PdfColor(158, 158, 158, 180)),
        bounds: Rect.fromLTWH(0, footerY + 20, pageSize.width, 15),
        format: PdfStringFormat(alignment: PdfTextAlignment.center),
      );
    }
  }

  // Helper methods
  void _drawCard(PdfGraphics graphics, Size pageSize, double yPosition, double height) {
    graphics.drawRectangle(
      brush: PdfSolidBrush(white),
      pen: PdfPen(PdfColor(200, 200, 200), width: 0.5),
      bounds: Rect.fromLTWH(pageMargin, yPosition, pageSize.width - (2 * pageMargin), height),
    );
  }

  void _drawCardHeader(PdfGraphics graphics, Size pageSize, double yPosition, String title) {
    final headerFont = PdfStandardFont(PdfFontFamily.helvetica, 14, style: PdfFontStyle.bold);
    
    graphics.drawString(
      title,
      headerFont,
      brush: PdfSolidBrush(darkGray),
      bounds: Rect.fromLTWH(pageMargin + cardPadding, yPosition, pageSize.width - 30, 20),
    );

    graphics.drawLine(
      PdfPen(lightGray, width: 1),
      Offset(pageMargin + cardPadding, yPosition + 25),
      Offset(pageSize.width - pageMargin - cardPadding, yPosition + 25),
    );
  }

  void _drawLabelValueRow(
    PdfGraphics graphics,
    Size pageSize,
    double yPosition,
    String label,
    String value,
    PdfFont labelFont,
    PdfFont valueFont, {
    PdfColor? labelColor,
    PdfColor? valueColor,
  }) {
    graphics.drawString(
      label,
      labelFont,
      brush: PdfSolidBrush(labelColor ?? darkGray),
      bounds: Rect.fromLTWH(pageMargin + cardPadding, yPosition, 200, 15),
    );

    graphics.drawString(
      value,
      valueFont,
      brush: PdfSolidBrush(valueColor ?? darkGray),
      bounds: Rect.fromLTWH(
        pageSize.width - pageMargin - cardPadding - 150,
        yPosition,
        150,
        15,
      ),
      format: PdfStringFormat(alignment: PdfTextAlignment.right),
    );
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(2);
  }
}

class ReportMetrics {
  final double totalIncome;
  final double totalExpenses;
  final double netFlow;
  final Map<String, double> categoryExpenses;

  ReportMetrics({
    required this.totalIncome,
    required this.totalExpenses,
    required this.netFlow,
    required this.categoryExpenses,
  });
}