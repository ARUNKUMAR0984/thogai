import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';
import 'dart:ui';

// ============================================================================
// PREMIUM FEATURE MANAGER
// ============================================================================
class PremiumFeatureManager {
  static const String _prefixKey = 'premium_feature_';
  
  // Feature identifiers
  static const String featureEditExpectedPace = 'edit_expected_pace';
  static const String featureDetailedInsights = 'detailed_insights';
  static const String featureCustomReports = 'custom_reports';
  
  // Check if feature is unlocked for today
  static Future<bool> isFeatureUnlockedToday(String featureId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefixKey$featureId';
    final unlockDateStr = prefs.getString(key);
    
    if (unlockDateStr == null) return false;
    
    final unlockDate = DateTime.parse(unlockDateStr);
    final today = DateTime.now();
    
    // Check if it's the same day
    return unlockDate.year == today.year &&
           unlockDate.month == today.month &&
           unlockDate.day == today.day;
  }
  
  // Unlock feature for today
  static Future<void> unlockFeatureForToday(String featureId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefixKey$featureId';
    final today = DateTime.now().toIso8601String();
    await prefs.setString(key, today);
  }
  
  // Get remaining time for today
  static String getRemainingTimeToday() {
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final remaining = endOfDay.difference(now);
    
    if (remaining.inHours > 0) {
      return '${remaining.inHours}h ${remaining.inMinutes % 60}m';
    } else {
      return '${remaining.inMinutes}m';
    }
  }
  
  // Get feature info
  static Map<String, dynamic> getFeatureInfo(String featureId) {
    switch (featureId) {
      case featureEditExpectedPace:
        return {
          'title': '🎯 Custom Spending Pace',
          'shortTitle': 'Custom Pace',
          'description': 'Set your own expected spending percentage instead of using the default time-based calculation. Perfect for planning your budget around payday cycles or specific spending goals.',
          'benefits': [
            '📊 Personalized budget tracking',
            '⚡ Real-time velocity comparison',
            '🎯 Custom milestone tracking',
            '📈 Better spending predictions',
          ],
          'howItWorks': [
            'Set your target spending percentage',
            'Compare actual vs expected pace',
            'Get real-time velocity alerts',
            'Adjust strategy as needed',
          ],
          'icon': Icons.speed,
          'color': Color(0xFF4C6FFF),
        };
      case featureDetailedInsights:
        return {
          'title': '📊 Advanced Insights',
          'shortTitle': 'Insights',
          'description': 'Unlock detailed spending analytics including category breakdowns, spending patterns, and predictive forecasting to make smarter financial decisions.',
          'benefits': [
            '📈 Category-wise analysis',
            '🔮 Spending predictions',
            '📊 Weekly/Monthly trends',
            '💡 Smart recommendations',
          ],
          'howItWorks': [
            'View detailed category breakdown',
            'Analyze spending patterns',
            'Get predictive forecasts',
            'Receive smart suggestions',
          ],
          'icon': Icons.insights,
          'color': Color(0xFF9C27B0),
        };
      case featureCustomReports:
        return {
          'title': '📑 Custom Reports',
          'shortTitle': 'Reports',
          'description': 'Generate detailed custom reports with date ranges, category filters, and export options. Perfect for tax preparation and financial planning.',
          'benefits': [
            '📅 Custom date ranges',
            '🏷️ Category filtering',
            '📤 Export to PDF/Excel',
            '📊 Visual charts & graphs',
          ],
          'howItWorks': [
            'Select custom date range',
            'Filter by categories',
            'Generate visual reports',
            'Export and share data',
          ],
          'icon': Icons.assessment,
          'color': Color(0xFFFF9800),
        };
      default:
        return {
          'title': 'Premium Feature',
          'shortTitle': 'Premium',
          'description': 'Unlock this premium feature for enhanced functionality.',
          'benefits': ['Enhanced features', 'Better experience'],
          'howItWorks': ['Watch ad', 'Unlock feature', 'Enjoy benefits'],
          'icon': Icons.star,
          'color': Colors.amber,
        };
    }
  }
}

// ============================================================================
// REWARDED AD MANAGER
// ============================================================================
class RewardedAdManager {
  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;
  bool _isAdLoading = false;
  
  // Load rewarded ad
  Future<void> loadRewardedAd() async {
    if (_isAdLoading || _isAdLoaded) return;
    
    _isAdLoading = true;
    
    await RewardedAd.load(
      adUnitId: AdHelper.RewardedAd,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isAdLoaded = true;
          _isAdLoading = false;
          _setupAdCallbacks();
        },
        onAdFailedToLoad: (error) {
          _isAdLoading = false;
          _isAdLoaded = false;
          debugPrint('RewardedAd failed to load: $error');
        },
      ),
    );
  }
  
  void _setupAdCallbacks() {
    _rewardedAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _isAdLoaded = false;
        loadRewardedAd(); // Preload next ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        _isAdLoaded = false;
        debugPrint('RewardedAd failed to show: $error');
      },
    );
  }
  
  // Show rewarded ad with callbacks
  Future<bool> showRewardedAd({
    required BuildContext context,
    required VoidCallback onRewardEarned,
  }) async {
    if (!_isAdLoaded || _rewardedAd == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ad not ready yet. Please try again in a moment.'),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }
    
    bool rewardEarned = false;
    
    _rewardedAd?.show(
      onUserEarnedReward: (ad, reward) {
        rewardEarned = true;
        onRewardEarned();
      },
    );
    
    return rewardEarned;
  }
  
  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isAdLoaded = false;
  }
  
  bool get isAdReady => _isAdLoaded && _rewardedAd != null;
}

// ============================================================================
// FEATURE UNLOCK DIALOG WITH VISUAL PREVIEW
// ============================================================================
class FeatureUnlockDialog extends StatefulWidget {
  final String featureId;
  final VoidCallback onUnlocked;
  final Widget? featurePreview; // Optional visual preview of the feature
  
  const FeatureUnlockDialog({
    Key? key,
    required this.featureId,
    required this.onUnlocked,
    this.featurePreview,
  }) : super(key: key);

  @override
  State<FeatureUnlockDialog> createState() => _FeatureUnlockDialogState();
}

class _FeatureUnlockDialogState extends State<FeatureUnlockDialog> with SingleTickerProviderStateMixin {
  final RewardedAdManager _adManager = RewardedAdManager();
  bool _isLoadingAd = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAd();
  }

  Future<void> _loadAd() async {
    await _adManager.loadRewardedAd();
    if (mounted) {
      setState(() {
        _isLoadingAd = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _adManager.dispose();
    super.dispose();
  }

  Future<void> _watchAdAndUnlock() async {
    if (!_adManager.isAdReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ad is still loading. Please wait...'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await _adManager.showRewardedAd(
      context: context,
      onRewardEarned: () async {
        await PremiumFeatureManager.unlockFeatureForToday(widget.featureId);
        
        if (mounted) {
          Navigator.pop(context, true);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Feature unlocked for today! 🎉'),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          
          widget.onUnlocked();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final featureInfo = PremiumFeatureManager.getFeatureInfo(widget.featureId);
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with gradient
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    featureInfo['color'] as Color,
                    (featureInfo['color'] as Color).withOpacity(0.7),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.lock_clock, size: 14, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'Unlocks for ${PremiumFeatureManager.getRemainingTimeToday()}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              featureInfo['title'] as String,
                              style: GoogleFonts.urbanist(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          featureInfo['icon'] as IconData,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Tab Bar
            Container(
              color: Colors.grey[100],
              child: TabBar(
                controller: _tabController,
                labelColor: featureInfo['color'] as Color,
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: featureInfo['color'] as Color,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: 'Preview'),
                  Tab(text: 'Benefits'),
                  Tab(text: 'How It Works'),
                ],
              ),
            ),
            
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Preview Tab
                  _buildPreviewTab(featureInfo),
                  // Benefits Tab
                  _buildBenefitsTab(featureInfo),
                  // How It Works Tab
                  _buildHowItWorksTab(featureInfo),
                ],
              ),
            ),
            
            // Action buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Watch a short ad to unlock this feature until midnight',
                            style: GoogleFonts.urbanist(
                              fontSize: 12,
                              color: Colors.blue[900],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey[400]!),
                          ),
                          child: Text(
                            'Maybe Later',
                            style: GoogleFonts.urbanist(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _isLoadingAd ? null : _watchAdAndUnlock,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: featureInfo['color'] as Color,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: _isLoadingAd
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.play_circle_outline, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Watch Ad & Unlock',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewTab(Map<String, dynamic> featureInfo) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.featurePreview != null) ...[
            Text(
              'Feature Preview',
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12),
            // Blurred preview
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: widget.featurePreview,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock, size: 48, color: Colors.white),
                            SizedBox(height: 8),
                            Text(
                              'Unlock to Access',
                              style: GoogleFonts.urbanist(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
          ],
          Text(
            'About This Feature',
            style: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Text(
            featureInfo['description'] as String,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsTab(Map<String, dynamic> featureInfo) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: (featureInfo['benefits'] as List).length,
      itemBuilder: (context, index) {
        final benefit = (featureInfo['benefits'] as List)[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (featureInfo['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.check_circle,
                  color: featureInfo['color'] as Color,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  benefit,
                  style: GoogleFonts.urbanist(
                    fontSize: 15,
                    color: Colors.grey[800],
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHowItWorksTab(Map<String, dynamic> featureInfo) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: (featureInfo['howItWorks'] as List).length,
      itemBuilder: (context, index) {
        final step = (featureInfo['howItWorks'] as List)[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: featureInfo['color'] as Color,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4),
                    Text(
                      step,
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        color: Colors.grey[800],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// HELPER FUNCTION TO CHECK AND UNLOCK FEATURES
// ============================================================================
Future<bool> checkAndUnlockFeature({
  required BuildContext context,
  required String featureId,
  required VoidCallback onUnlocked,
  Widget? featurePreview,
}) async {
  // Check if already unlocked today
  final isUnlocked = await PremiumFeatureManager.isFeatureUnlockedToday(featureId);
  
  if (isUnlocked) {
    onUnlocked();
    return true;
  }
  
  // Show unlock dialog
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => FeatureUnlockDialog(
      featureId: featureId,
      onUnlocked: onUnlocked,
      featurePreview: featurePreview,
    ),
  );
  
  return result ?? false;
}