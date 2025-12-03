import '../core/utils/preference_helper.dart';
import '../models/settings_model.dart';

class SettingsRepository {
  Future<SettingsModel> getSettings() async {
    final currency = await PreferencesHelper.getCurrency();
    final isDarkMode = await PreferencesHelper.isDarkMode();
    return SettingsModel(currency: currency, isDarkMode: isDarkMode);
  }

  Future<void> saveSettings(SettingsModel settings) async {
    await PreferencesHelper.setCurrency(settings.currency);
    await PreferencesHelper.setDarkMode(settings.isDarkMode);
  }
}
