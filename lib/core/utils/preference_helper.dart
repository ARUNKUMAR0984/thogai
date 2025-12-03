import 'package:shared_preferences/shared_preferences.dart';

class PreferencesHelper {
  static const String _seenOnboardingKey = "seenOnboarding";
  static const String _userNameKey = "userName";
  static const String _userAgeKey = "userAge";
  static const String _currencyKey = "currency";
  static const String _darkModeKey = "darkMode";
  // This key is now explicitly for the Monthly Budget's Spending Pace
  static const String _expectedPercentageKey = "expectedPercentage"; 
  
  // NEW KEY: Dedicated key for the Savings Rate Goal
  static const String _savingsRateGoalKey = "savingsRateGoal"; 
  static const String _dashboardTourKey = 'has_seen_dashboard_tour';
  static const String _savingsRateGoalKey1 = 'savings_rate_goal';
  
  // Existing methods...
  
  // Dashboard tour methods
  static Future<bool> hasSeenDashboardTour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_dashboardTourKey) ?? false;
  }
  
  static Future<void> setDashboardTourSeen(bool seen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dashboardTourKey, seen);
  }
  
  // Savings rate goal methods
  static Future<double> getSavingsRateGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_savingsRateGoalKey) ?? 0.0;
  }
  
  static Future<void> setSavingsRateGoal(double goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_savingsRateGoalKey, goal);
  }
  
  // Reset tour (optional - for testing or settings)
  static Future<void> resetDashboardTour() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dashboardTourKey, false);
  }

  // Onboarding
  static Future<void> setOnboardingSeen(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenOnboardingKey, value);
  }

  static Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seenOnboardingKey) ?? false;
  }

  // User Info
  static Future<void> setUserInfo(String name, int age) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
    await prefs.setInt(_userAgeKey, age);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<int?> getUserAge() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userAgeKey);
  }

  static Future<bool> hasUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userNameKey) && prefs.containsKey(_userAgeKey);
  }

  // Currency Settings
  static Future<void> setCurrency(String currencyCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currencyCode);
  }

  static Future<String> getCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey) ?? 'INR'; // Default to INR
  }

  // Dark Mode
  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  static Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false; // Default to light mode
  }
  
  // Monthly Budget Spending Pace (Used by MyBudgetScreen)
  static Future<void> setExpectedPercentage(double percentage) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_expectedPercentageKey, percentage);
  }

  // Gets the custom expected percentage. Defaults to 0.0 (auto-calculated) if not set.
  static Future<double> getExpectedPercentage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_expectedPercentageKey) ?? 0.0;
  }
  
  // NEW: Net Savings Rate Goal (Used by DashboardScreen)
  static Future<void> setSavingsRateGoal1(double percentage) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_savingsRateGoalKey, percentage);
  }

  // NEW: Gets the Net Savings Rate Goal. Defaults to 0.0 if not set.
  static Future<double> getSavingsRateGoal1() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_savingsRateGoalKey) ?? 0.0;
  }
}