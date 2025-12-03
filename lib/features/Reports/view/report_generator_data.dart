import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:thogai/core/utils/pdf_helper.dart';
import 'package:thogai/repository/transaction_repository.dart';
import 'package:thogai/repository/budget_repository.dart';

class ReportGeneratorDataService {
  final PdfReportGenerator _pdfGenerator = PdfReportGenerator();
  final TransactionRepository _transactionRepository = TransactionRepository();
  final BudgetRepository _budgetRepository = BudgetRepository();

  // ============= DATA LOADING =============

  Future<Map<String, dynamic>> loadMetrics(DateTime selectedMonth) async {
    final startOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endOfMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0, 23, 59, 59);

    final transactions = _transactionRepository.getTransactionsByDateRange(
      startDate: startOfMonth.subtract(const Duration(seconds: 1)),
      endDate: endOfMonth.add(const Duration(seconds: 1)),
    );

    final expenses = transactions.where((t) => t.isExpense).toList();
    final income = transactions.where((t) => !t.isExpense).toList();

    final totalExpenses = expenses.fold(0.0, (sum, t) => sum + t.amount);
    final totalIncome = income.fold(0.0, (sum, t) => sum + t.amount);

    final Map<String, double> categoryExpenses = {};
    for (var tx in expenses) {
      categoryExpenses[tx.category] = (categoryExpenses[tx.category] ?? 0) + tx.amount;
    }

    String topCategory = 'N/A';
    double topCategoryAmount = 0;
    if (categoryExpenses.isNotEmpty) {
      final sortedEntries = categoryExpenses.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      topCategory = sortedEntries.first.key;
      topCategoryAmount = sortedEntries.first.value;
    }

    final avgExpense = expenses.isEmpty ? 0.0 : totalExpenses / expenses.length;
    final budget = _budgetRepository.getBudget();
    final budgetGoal = budget?.monthlyGoal ?? 0;
    final remaining = _budgetRepository.getRemainingBudget();

    return {
      'totalTransactions': transactions.length,
      'totalExpenses': totalExpenses,
      'totalIncome': totalIncome,
      'expenseCount': expenses.length,
      'incomeCount': income.length,
      'avgExpense': avgExpense,
      'topCategory': topCategory,
      'topCategoryAmount': topCategoryAmount,
      'categoryCount': categoryExpenses.length,
      'budgetGoal': budgetGoal,
      'remaining': remaining,
      'categoryExpenses': categoryExpenses,
    };
  }

  // ============= MONTH SELECTION =============

  Future<DateTime?> selectMonth(BuildContext context, DateTime currentMonth) async {
    return await showDatePicker(
      context: context,
      initialDate: currentMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Select Month',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2196F3),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  // ============= REPORT GENERATION =============

  Future<String> generateReport(DateTime month) async {
    return await _pdfGenerator.generateMonthlyReport(month: month);
  }

  // ============= REPORT SHARING =============

  Future<void> shareReport(String filePath, DateTime month) async {
    final file = File(filePath);
    if (await file.exists()) {
      final xFile = XFile(filePath);
      await Share.shareXFiles(
        [xFile],
        subject: 'Budget Report - ${DateFormat('MMMM yyyy').format(month)}',
        text: 'Here is my monthly budget report for ${DateFormat('MMMM yyyy').format(month)}',
      );
    }
  }

  // ============= REPORT DELETION =============

  Future<bool?> showDeleteConfirmation(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Report',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to delete this report?',
          style: GoogleFonts.urbanist(color: Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.urbanist(color: Colors.grey[600])),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF5252)),
            child: Text('Delete', style: GoogleFonts.urbanist(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> deleteReport(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}