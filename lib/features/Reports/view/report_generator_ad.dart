import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:thogai/core/themes/app_theme.dart';

class ReportGeneratorAdService {
  final VoidCallback onAdStateChanged;

  ReportGeneratorAdService({required this.onAdStateChanged});

  BannerAd? _bannerAd;
  RewardedAd? _rewardedAd;

  bool _isBannerAdLoaded = false;
  bool _isRewardedAdLoaded = false;
  bool _isAdLoading = true;

  bool get isBannerAdLoaded => _isBannerAdLoaded;
  bool get isRewardedAdLoaded => _isRewardedAdLoaded;
  bool get isAdLoading => _isAdLoading;

  // ✅ TEST REWARDED AD UNIT IDS (Google)
  static String get rewardedTestAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  // ✅ TEST BANNER AD UNIT IDS (Google)
  static String get bannerTestAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  // ================== INITIALIZATION ==================
  void initializeAds() {
    _loadBannerAd();
    _loadRewardedAd();
  }

  void dispose() {
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
  }

  // ================== BANNER AD ==================
  void _loadBannerAd() {
    _isAdLoading = true;
    onAdStateChanged();

    _bannerAd = BannerAd(
      adUnitId: bannerTestAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _isBannerAdLoaded = true;
          _isAdLoading = false;
          onAdStateChanged();
          debugPrint('✅ Banner ad loaded successfully');
        },
        onAdFailedToLoad: (ad, err) {
          _isAdLoading = false;
          _isBannerAdLoaded = false;
          ad.dispose();
          debugPrint('❌ BannerAd failed to load: $err');
          onAdStateChanged();
        },
      ),
    );

    _bannerAd!.load();
  }

  Widget buildBannerAdWidget() {
    if (_bannerAd == null || !_isBannerAdLoaded) return const SizedBox.shrink();
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  // ================== REWARDED AD ==================
  void _loadRewardedAd() {
    _isRewardedAdLoaded = false;
    debugPrint("🔄 Loading rewarded ad...");

    RewardedAd.load(
      adUnitId: rewardedTestAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdLoaded = true;
          onAdStateChanged();
          debugPrint("✅ Rewarded ad loaded successfully");
        },
        onAdFailedToLoad: (error) {
          _isRewardedAdLoaded = false;
          debugPrint('❌ Rewarded ad failed to load: $error');
          onAdStateChanged();
          
          // Retry after delay
          Future.delayed(const Duration(seconds: 30), () {
            if (!_isRewardedAdLoaded) {
              debugPrint("🔄 Retrying to load rewarded ad...");
              _loadRewardedAd();
            }
          });
        },
      ),
    );
  }

  // ================== SHOW REWARDED AD FOR REPORT GENERATION ==================
  Future<bool> showRewardedAdForReport(BuildContext context) async {
    // Check if ad is ready
    if (!_isRewardedAdLoaded || _rewardedAd == null) {
      _showAdNotReadyDialog(context);
      return false;
    }

    // Show confirmation dialog
    final shouldProceed = await _showAdConfirmationDialog(context);
    if (!shouldProceed) {
      return false; // User cancelled
    }

    // Show the rewarded ad and wait for completion
    return await _showRewardedAdAndWait(context);
  }

  void _showAdNotReadyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.warningColor(context).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.hourglass_empty_rounded,
                color: AppTheme.warningColor(context),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'Ad Loading...',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'The ad is still loading. Please wait a moment and try again.',
          style: GoogleFonts.urbanist(
            fontSize: 14,
            color: AppTheme.textSecondary(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showAdConfirmationDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.play_circle_outline_rounded,
                color: Color(0xFFFFB300),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'Generate Report',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To generate your report, please watch a short ad (15–30 seconds).',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: AppTheme.textSecondary(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildBenefitItem('Supports free app development', context),
            _buildBenefitItem('Unlocks report instantly', context),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary(context),
              ),
            ),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: Text(
              'Watch Ad',
              style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  // ================== SHOW REWARDED AD AND WAIT FOR COMPLETION ==================
  Future<bool> _showRewardedAdAndWait(BuildContext context) async {
    if (!_isRewardedAdLoaded || _rewardedAd == null) {
      return false;
    }

    final completer = Completer<bool>();
    bool rewardEarned = false;

    // Set up callbacks before showing the ad
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        debugPrint("📺 Rewarded ad is now showing");
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint("✅ Ad dismissed. Reward earned: $rewardEarned");
        ad.dispose();
        _isRewardedAdLoaded = false;
        
        // Complete with reward status
        if (!completer.isCompleted) {
          completer.complete(rewardEarned);
        }
        
        // Load next ad for future use
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('❌ Rewarded ad failed to show: $error');
        ad.dispose();
        _isRewardedAdLoaded = false;
        
        if (!completer.isCompleted) {
          completer.complete(false);
        }
        
        // Load next ad
        _loadRewardedAd();
        
        // Show error to user
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Failed to show ad. Please try again."),
              backgroundColor: AppTheme.errorColor(context),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );

    // Show the ad with reward callback
    try {
      await _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          rewardEarned = true;
          debugPrint("🎁 User earned reward: ${reward.amount} ${reward.type}");
        },
      );
    } catch (e) {
      debugPrint("❌ Error showing rewarded ad: $e");
      if (!completer.isCompleted) {
        completer.complete(false);
      }
    }

    // Wait for the ad to be dismissed
    return await completer.future;
  }

  Widget _buildBenefitItem(String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF00BFA5), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.urbanist(
                fontSize: 14,
                color: AppTheme.textPrimary(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}