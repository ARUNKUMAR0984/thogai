import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 3)
class BudgetModel extends HiveObject {
  @HiveField(0)
  double monthlyGoal;

  @HiveField(1)
  DateTime lastUpdated;

  // 🎯 FIX 1: Make the new field explicitly nullable (double?). 
  // This allows Hive to read null from old data without crashing.
  @HiveField(2)
  double? expectedPercentage; 

  BudgetModel({
    required this.monthlyGoal,
    required this.lastUpdated,
    // 🎯 Use null or provide a default if null
    this.expectedPercentage, 
  });

  factory BudgetModel.fromMap(Map<dynamic, dynamic> map) {
    return BudgetModel(
      monthlyGoal: map['monthlyGoal']?.toDouble() ?? 0.0,
      lastUpdated: map['lastUpdated'] ?? DateTime.now(),
      // 🎯 It's now safe to read this as a nullable type.
      // map['expectedPercentage'] will either be a double or null.
      expectedPercentage: map['expectedPercentage']?.toDouble(), 
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'monthlyGoal': monthlyGoal,
      'lastUpdated': lastUpdated,
      'expectedPercentage': expectedPercentage,
    };
  }

  BudgetModel copyWith({
    double? monthlyGoal,
    DateTime? lastUpdated,
    double? expectedPercentage,
  }) {
    return BudgetModel(
      monthlyGoal: monthlyGoal ?? this.monthlyGoal,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      // Handle the nullable field carefully in copyWith
      expectedPercentage: expectedPercentage ?? this.expectedPercentage,
    );
  }
}