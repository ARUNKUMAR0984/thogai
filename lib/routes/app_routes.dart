import 'package:flutter/material.dart';
import 'package:thogai/features/Reports/view/Report_generation.dart';
import 'package:thogai/features/analytics/view/analysis_screen.dart';

// --- Core Screens ---
import 'package:thogai/features/splash/view/splash_screen.dart';
import 'package:thogai/features/onboarding/view/onboarding_screen.dart';
import 'package:thogai/features/dashboard/view/dashboard_screen.dart';
import 'package:thogai/features/transactions/view/add_transaction_screen.dart';
import 'package:thogai/features/transactions/view/transaction_history_screen.dart';
import 'package:thogai/features/categories/view/category_management_screen.dart';
import 'package:thogai/features/settings/view/setting_screen.dart';
import 'package:thogai/features/user_info/view/user_info_screen.dart';
import 'package:thogai/features/Budget/view/budget_screen.dart';

// --- New Analytics Screen ---



class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String addTransaction = '/add_transaction';
  static const String transactionHistory = '/transaction_history';
  static const String categoryManagement = '/category_management';
  static const String settings = '/settings';
  static const String userinfo = '/userinfo';
  static const String analytics_Screen = '/analytics_Screen';
  static const String mybudget = '/budget';
  static const String editTransaction = '/edit_transaction'; 
  static const String reports_screen ='/reportscreen';

  static final routes = <String, WidgetBuilder>{
    splash: (_) => const SplashScreen(),
    onboarding: (_) => const OnboardingScreen(),
    dashboard: (_) => const DashboardScreen(),
    addTransaction: (_) => const AddTransactionScreen(),
    transactionHistory: (_) => const TransactionHistoryScreen(),
    categoryManagement: (_) => const CategoryManagementScreen(),
    settings: (_) => const SettingsScreen(),
    userinfo: (_) => const UserInfoScreen(),
    mybudget: (_) => const MyBudgetScreen(),

    // ✅ New Analytics Screen route added here
    analytics_Screen: (_) => AnalyticsScreen(),
    reports_screen: (_) => ReportGeneratorScreen()
  };
}
