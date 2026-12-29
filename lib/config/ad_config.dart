import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Centralized Google AdMob configuration for Noor.
///
/// Pass `--dart-define=USE_TEST_ADS=true` during development/testing so you
/// never serve real ads to your own device (protects your AdMob account).
class AdConfig {
  static const bool useTestAds = bool.fromEnvironment(
    'USE_TEST_ADS',
    defaultValue: false,
  );

  // Real Noor AdMob IDs (Android)
  static const String androidAppId =
      'ca-app-pub-2773950400512551~3095507868';
  static const String _androidBannerReal =
      'ca-app-pub-2773950400512551/7665308265';
  static const String _androidInterstitialReal =
      'ca-app-pub-2773950400512551/1786771953';

  // Official Google sample test IDs (safe for debugging)
  static const String _androidBannerTest =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _androidInterstitialTest =
      'ca-app-pub-3940256099942544/1033173712';

  static const String _iosBannerTest =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _iosInterstitialTest =
      'ca-app-pub-3940256099942544/4411468910';

  /// Returns true only on mobile platforms where AdMob SDK is supported.
  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String get bannerAdUnitId {
    if (!kIsWeb && Platform.isAndroid) {
      return useTestAds ? _androidBannerTest : _androidBannerReal;
    }
    if (!kIsWeb && Platform.isIOS) {
      return _iosBannerTest;
    }
    return '';
  }

  static String get interstitialAdUnitId {
    if (!kIsWeb && Platform.isAndroid) {
      return useTestAds ? _androidInterstitialTest : _androidInterstitialReal;
    }
    if (!kIsWeb && Platform.isIOS) {
      return _iosInterstitialTest;
    }
    return '';
  }

  /// Minimum time between two interstitial ads to keep UX respectful.
  static const Duration interstitialCooldown = Duration(minutes: 3);

  /// Minimum number of eligible non-Quran tab switches before attempting an interstitial.
  static const int tabSwitchesBeforeInterstitial = 4;
}
