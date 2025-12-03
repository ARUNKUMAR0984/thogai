import 'package:hive/hive.dart';
part 'settings_model.g.dart';

@HiveType(typeId: 2)
class SettingsModel {
  @HiveField(0)
  String currency;

  @HiveField(1)
  bool isDarkMode;

  SettingsModel({
    required this.currency,
    required this.isDarkMode,
  });
}
