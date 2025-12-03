// lib/core/utils/currency_helper.dart

import '../../repository/settings_repository.dart';

class CurrencyHelper {
  static final SettingsRepository _repository = SettingsRepository();

  // Original method: returns currency symbol
  static String getCurrencySymbol(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      case 'AUD':
        return 'A\$';
      case 'CAD':
        return 'C\$';
      case 'CHF':
        return 'Fr';
      case 'CNY':
        return '¥';
      case 'SEK':
        return 'kr';
      case 'NZD':
        return 'NZ\$';
      default:
        return '₹';
    }
  }

  // New method: returns safe ASCII currency code for PDFs
  static String getSafeCurrencySymbol(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'INR':
        return 'INR';
      case 'USD':
        return 'USD';
      case 'EUR':
        return 'EUR';
      case 'GBP':
        return 'GBP';
      case 'JPY':
        return 'JPY';
      case 'AUD':
        return 'AUD';
      case 'CAD':
        return 'CAD';
      case 'CHF':
        return 'CHF';
      case 'CNY':
        return 'CNY';
      case 'SEK':
        return 'SEK';
      case 'NZD':
        return 'NZD';
      default:
        return 'INR';
    }
  }

  // ✅ Get current currency symbol (async)
  static Future<String> getCurrentSymbol() async {
    final settings = await _repository.getSettings();
    return getCurrencySymbol(settings.currency);
  }

  // ✅ Get safe currency symbol for PDF (async)
  static Future<String> getSafeCurrentSymbol() async {
    final settings = await _repository.getSettings();
    return getSafeCurrencySymbol(settings.currency);
  }

  // ✅ Format amount with currency symbol
  static Future<String> formatAmount(double amount, {bool showDecimals = false}) async {
    final symbol = await getCurrentSymbol();
    final absAmount = amount.abs();

    if (showDecimals) {
      return '$symbol${absAmount.toStringAsFixed(2)}';
    } else {
      return '$symbol${absAmount.toStringAsFixed(0)}';
    }
  }

  // ✅ Format amount with sign (+ or -)
  static Future<String> formatAmountWithSign(double amount, {bool showDecimals = false, required bool isExpense}) async {
    final isNegative = amount < 0;
    final sign = isNegative ? '-' : '+';
    final formattedAmount = await formatAmount(amount, showDecimals: showDecimals);
    return '$sign$formattedAmount';
  }

  // ✅ Get currency code (async)
  static Future<String> getCurrentCurrencyCode() async {
    final settings = await _repository.getSettings();
    return settings.currency;
  }

  // Get currency full name
  static String getCurrencyName(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'INR':
        return 'Indian Rupee';
      case 'USD':
        return 'US Dollar';
      case 'EUR':
        return 'Euro';
      case 'GBP':
        return 'British Pound';
      case 'JPY':
        return 'Japanese Yen';
      case 'AUD':
        return 'Australian Dollar';
      case 'CAD':
        return 'Canadian Dollar';
      case 'CHF':
        return 'Swiss Franc';
      case 'CNY':
        return 'Chinese Yuan';
      case 'SEK':
        return 'Swedish Krona';
      case 'NZD':
        return 'New Zealand Dollar';
      default:
        return 'Indian Rupee';
    }
  }
}
