
import 'dart:io';

class AdHelper {

  static String get dashboardBannerAdUnitId {
    
    return 'ca-app-pub-4392309299086246/9619643871';
  }
  static String get interstistalad {
    return 'ca-app-pub-4392309299086246/3818606566';
  }

static String get RewardedAd{
  return 'ca-app-pub-4392309299086246/3042998363';
}

// In your AdHelper class, add:

// Test Rewarded Ad IDs
static String get rewardedAdUnitId {
  if (Platform.isAndroid) {
    return 'ca-app-pub-3940256099942544/5224354917'; // Android Test Rewarded
  } else if (Platform.isIOS) {
    return 'ca-app-pub-3940256099942544/1712485313'; // iOS Test Rewarded
  }
  throw UnsupportedError('Unsupported platform');
}

}
