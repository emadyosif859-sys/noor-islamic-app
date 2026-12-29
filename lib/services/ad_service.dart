import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';

/// Manages Google Mobile Ads initialization and respectful interstitial ads.
/// Never displays ads inside the Quran reading screen.
class AdService {
  InterstitialAd? _interstitialAd;
  bool _isLoadingInterstitial = false;
  DateTime? _lastInterstitialShown;
  int _eligibleActionCount = 0;

  bool get isReady => _interstitialAd != null;

  Future<void> initialize() async {
    if (!AdConfig.isSupported) return;
    try {
      await MobileAds.instance.initialize();
      loadInterstitial();
    } catch (e) {
      debugPrint('AdMob init skipped: $e');
    }
  }

  void loadInterstitial() {
    if (!AdConfig.isSupported || _isLoadingInterstitial || _interstitialAd != null) {
      return;
    }
    final unitId = AdConfig.interstitialAdUnitId;
    if (unitId.isEmpty) return;

    _isLoadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              loadInterstitial();
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              debugPrint('Interstitial failed to show: $err');
              ad.dispose();
              _interstitialAd = null;
              loadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitialAd = null;
          _isLoadingInterstitial = false;
        },
      ),
    );
  }

  /// Tracks a non-Quran navigation action and shows an interstitial only if
  /// the cooldown and action threshold are both satisfied.
  void registerEligibleActionAndMaybeShow() {
    if (!AdConfig.isSupported) return;
    _eligibleActionCount += 1;

    if (_eligibleActionCount < AdConfig.tabSwitchesBeforeInterstitial) {
      return;
    }

    final now = DateTime.now();
    if (_lastInterstitialShown != null &&
        now.difference(_lastInterstitialShown!) < AdConfig.interstitialCooldown) {
      return;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      loadInterstitial();
      return;
    }

    _eligibleActionCount = 0;
    _lastInterstitialShown = now;
    _interstitialAd = null;
    ad.show();
  }

  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
}
