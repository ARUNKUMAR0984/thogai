// lib/helpers/date_range_helper.dart

class DateRange {
  final DateTime startDate;
  final DateTime endDate;

  DateRange(this.startDate, this.endDate);
}

class DateRangeHelper {
  // Helper to get a DateTime object for the first day of the week (Monday)
  static DateTime _getStartOfWeek(DateTime date) {
    // Dart's DateTime.weekday: 1 (Monday) to 7 (Sunday)
    // To get Monday: date.day - (date.weekday - 1)
    return DateTime(date.year, date.month, date.day - (date.weekday - 1));
  }

  // Helper to get a DateTime object for the end of the day
  static DateTime _endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  // --- Week Range ---

  static DateRange getCurrentWeekRange(DateTime now) {
    final start = _getStartOfWeek(now);
    final end = _endOfDay(start.add(const Duration(days: 6)));
    return DateRange(start, end);
  }
  
  static DateRange getLastWeekRange(DateTime now) {
    final lastWeek = now.subtract(const Duration(days: 7));
    final start = _getStartOfWeek(lastWeek);
    final end = _endOfDay(start.add(const Duration(days: 6)));
    return DateRange(start, end);
  }

  // --- Month Range ---

  static DateRange getCurrentMonthRange(DateTime now) {
    final start = DateTime(now.year, now.month, 1);
    final end = _endOfDay(DateTime(now.year, now.month + 1, 0));
    return DateRange(start, end);
  }

  static DateRange getLastMonthRange(DateTime now) {
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    final start = DateTime(lastMonth.year, lastMonth.month, 1);
    final end = _endOfDay(DateTime(lastMonth.year, lastMonth.month + 1, 0));
    return DateRange(start, end);
  }

  // --- Year Range ---

  static DateRange getCurrentYearRange(DateTime now) {
    final start = DateTime(now.year, 1, 1);
    final end = _endOfDay(DateTime(now.year, 12, 31));
    return DateRange(start, end);
  }

  static DateRange getLastYearRange(DateTime now) {
    final lastYear = DateTime(now.year - 1, 1, 1);
    final start = DateTime(lastYear.year, 1, 1);
    final end = _endOfDay(DateTime(lastYear.year, 12, 31));
    return DateRange(start, end);
  }
}