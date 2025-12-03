import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:thogai/core/themes/ThemeProvider.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';
import 'package:thogai/routes/app_routes.dart';
import '../../../repository/settings_repository.dart';
import '../../../models/settings_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsRepository _repository = SettingsRepository();
  late Future<SettingsModel> _settingsFuture;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  bool _isAdLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _settingsFuture = _repository.getSettings();
  }

  void _loadBannerAd() {
    setState(() => _isAdLoading = true);

    _bannerAd = BannerAd(
      adUnitId: AdHelper.dashboardBannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _isBannerAdLoaded = true;
            _isAdLoading = false;
          });
        },
        onAdFailedToLoad: (ad, err) {
          if (!mounted) return;
          setState(() {
            _isAdLoading = false;
            _isBannerAdLoaded = false;
          });
          ad.dispose();
          debugPrint('Dashboard BannerAd failed to load: $err');
        },
      ),
    );

    _bannerAd!.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _refreshSettings() async {
    setState(() {
      _settingsFuture = _repository.getSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.read<ThemeCubit>();
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Settings",
          style: GoogleFonts.urbanist(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<SettingsModel>(
        future: _settingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error loading settings",
                style: TextStyle(color: colorScheme.onSurface),
              ),
            );
          } else if (!snapshot.hasData) {
            return Center(
              child: Text(
                "No settings available",
                style: TextStyle(color: colorScheme.onSurface),
              ),
            );
          }

          final settings = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refreshSettings,
            color: colorScheme.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Currency Setting
                    _buildSettingItem(
                      context: context,
                      icon: Icons.currency_exchange,
                      iconColor: const Color(0xFF2196F3),
                      title: "Currency",
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            settings.currency,
                            style: GoogleFonts.urbanist(
                              fontSize: 14,
                              color: colorScheme.onSurface.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_drop_down,
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ],
                      ),
                      onTap: () => _showCurrencyDialog(settings),
                    ),

                    const SizedBox(height: 12),

                    // Dark Mode Toggle
                    Container(
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withOpacity(0.3)
                                : Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF673AB7).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.dark_mode,
                            color: Color(0xFF673AB7),
                            size: 22,
                          ),
                        ),
                        title: Text(
                          "Dark Mode",
                          style: GoogleFonts.urbanist(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        trailing: Switch(
                          value: isDark,
                          activeColor: colorScheme.primary,
                          onChanged: (_) {
                            themeCubit.toggleTheme();
                            _repository.saveSettings(
                              SettingsModel(
                                currency: settings.currency,
                                isDarkMode: !settings.isDarkMode,
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Manage Categories
                    _buildSettingItem(
                      context: context,
                      icon: Icons.category_outlined,
                      iconColor: const Color(0xFF00BFA5),
                      title: "Manage Categories",
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                      onTap: () =>
                          Navigator.pushNamed(context, '/category_management'),
                    ),

                    const SizedBox(height: 12),

                    // My Budget
                    _buildSettingItem(
                      context: context,
                      icon: Icons.receipt_long_rounded,
                      iconColor: const Color(0xFF2196F3),
                      title: "My Budget",
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.mybudget),
                    ),

                    const SizedBox(height: 12),

                    // Transaction History
                    _buildSettingItem(
                      context: context,
                      icon: Icons.history,
                      iconColor: const Color(0xFFFF9800),
                      title: "Transaction History",
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.transactionHistory,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Reports
                    _buildSettingItem(
                      context: context,
                      icon: Icons.picture_as_pdf,
                      iconColor: const Color(0xFFF44336),
                      title: "Reports",
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.reports_screen,
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _buildAdBottomBar(context, isDark),
    );
  }

  Widget _buildAdBottomBar(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: _isAdLoading
            ? Container(
                height: 50,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? Colors.grey[600]! : Colors.grey[400]!,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Loading Ad...',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : _isBannerAdLoaded && _bannerAd != null
                ? Container(
                    alignment: Alignment.center,
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  )
                : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.urbanist(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  void _showCurrencyDialog(SettingsModel currentSettings) {
    final currencies = [
      {'code': 'INR', 'name': 'Indian Rupee', 'symbol': '₹'},
      {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
      {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      {'code': 'GBP', 'name': 'British Pound', 'symbol': '£'},
      {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
      {'code': 'AUD', 'name': 'Australian Dollar', 'symbol': 'A\$'},
      {'code': 'CAD', 'name': 'Canadian Dollar', 'symbol': 'C\$'},
    ];

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                // Drag Handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[600] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Select Currency",
                    style: GoogleFonts.urbanist(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Currency List
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: currencies.length,
                    itemBuilder: (context, index) {
                      final currency = currencies[index];
                      final isSelected =
                          currentSettings.currency == currency['code'];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primary.withOpacity(0.1)
                                : (isDark
                                    ? Colors.grey[800]
                                    : Colors.grey[100]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              currency['symbol']!,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? colorScheme.primary
                                    : (isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600]),
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          currency['name']!,
                          style: GoogleFonts.urbanist(
                            fontSize: 15,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? colorScheme.onSurface
                                : colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                color: colorScheme.primary,
                              )
                            : null,
                        onTap: () async {
                          await _repository.saveSettings(
                            SettingsModel(
                              currency: currency['code']!,
                              isDarkMode: currentSettings.isDarkMode,
                            ),
                          );
                          _refreshSettings();
                          if (mounted) Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}