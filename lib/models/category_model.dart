import 'package:hive/hive.dart';
part 'category_model.g.dart';
@HiveType(typeId: 1)
class CategoryModel {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String icon;

  @HiveField(3, defaultValue: "expense")
  String? type; // Nullable with default

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    this.type,
  });

  String getType() => type ?? "expense"; // Helper
}

