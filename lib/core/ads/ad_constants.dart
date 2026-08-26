import 'package:flutter/foundation.dart';

/// AdMob identifiers and display policy for this Android-only app.
///
/// Debug/profile builds always use Google's demo inventory. Only a true
/// release build can reach the production ad unit IDs.
abstract final class AdConstants {
  static const String debugAppId =
      'ca-app-pub-3940256099942544~3347511713';
  static const String releaseAppId =
      'ca-app-pub-7750014335209691~8118114384';

  static const String _debugBannerAdUnitId =
      'ca-app-pub-3940256099942544/9214589741';
  static const String _releaseBannerAdUnitId =
      'ca-app-pub-7750014335209691/6583717035';

  static const String _debugInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _releaseInterstitialAdUnitId =
      'ca-app-pub-7750014335209691/7705227017';

  static String get bannerAdUnitId =>
      kReleaseMode ? _releaseBannerAdUnitId : _debugBannerAdUnitId;

  static String get interstitialAdUnitId =>
      kReleaseMode ? _releaseInterstitialAdUnitId : _debugInterstitialAdUnitId;

  /// Keep full-screen ads sparse for this short-session utility app.
  static const int interstitialEveryCompletedFlows = 6;
  static const Duration interstitialCooldown = Duration(minutes: 2);
}
