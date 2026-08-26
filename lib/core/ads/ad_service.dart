import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_constants.dart';

class AdState {
  const AdState({
    this.canRequestAds = false,
    this.sdkInitialized = false,
    this.privacyOptionsRequired = false,
  });

  final bool canRequestAds;
  final bool sdkInitialized;
  final bool privacyOptionsRequired;

  bool get ready => canRequestAds && sdkInitialized;

  AdState copyWith({
    bool? canRequestAds,
    bool? sdkInitialized,
    bool? privacyOptionsRequired,
  }) {
    return AdState(
      canRequestAds: canRequestAds ?? this.canRequestAds,
      sdkInitialized: sdkInitialized ?? this.sdkInitialized,
      privacyOptionsRequired:
          privacyOptionsRequired ?? this.privacyOptionsRequired,
    );
  }
}

final adServiceProvider = NotifierProvider<AdService, AdState>(AdService.new);

class AdService extends Notifier<AdState> {
  InterstitialAd? _interstitialAd;
  bool _consentFlowStarted = false;
  bool _sdkInitializationStarted = false;
  bool _interstitialLoading = false;
  int _completedFlowCount = 0;
  DateTime? _lastInterstitialAt;

  @override
  AdState build() {
    ref.onDispose(() {
      _interstitialAd?.dispose();
      _interstitialAd = null;
    });
    return const AdState();
  }

  /// Call once per app launch. This deliberately lives outside widget startup
  /// so widget tests never invoke platform ad channels unless they opt in.
  void initialize() {
    if (_consentFlowStarted) return;
    _consentFlowStarted = true;

    final params = ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        await _refreshPrivacyOptionsRequirement();

        // Previous-session consent may already allow ads, so check now as
        // recommended by UMP. `_initializeSdkIfAllowed` is idempotent.
        await _initializeSdkIfAllowed();

        unawaited(
          ConsentForm.loadAndShowConsentFormIfRequired((formError) async {
            if (formError != null) {
              debugPrint(
                'UMP consent form error ${formError.errorCode}: '
                '${formError.message}',
              );
            }

            await _refreshPrivacyOptionsRequirement();
            await _initializeSdkIfAllowed();
          }),
        );
      },
      (formError) async {
        debugPrint(
          'UMP consent update error ${formError.errorCode}: '
          '${formError.message}',
        );

        // UMP can still have a valid cached consent decision from an earlier
        // launch, so always check canRequestAds even after update failure.
        await _refreshPrivacyOptionsRequirement();
        await _initializeSdkIfAllowed();
      },
    );
  }

  Future<void> _initializeSdkIfAllowed() async {
    final canRequestAds = await ConsentInformation.instance.canRequestAds();
    if (!canRequestAds) {
      final ad = _interstitialAd;
      _interstitialAd = null;
      if (ad != null) await ad.dispose();
      state = state.copyWith(canRequestAds: false);
      return;
    }

    state = state.copyWith(canRequestAds: true);
    if (_sdkInitializationStarted) return;
    _sdkInitializationStarted = true;

    try {
      await MobileAds.instance.initialize();
      state = state.copyWith(sdkInitialized: true);
      _loadInterstitial();
    } catch (error) {
      _sdkInitializationStarted = false;
      debugPrint('Mobile Ads initialization failed: $error');
    }
  }

  Future<void> _refreshPrivacyOptionsRequirement() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      state = state.copyWith(
        privacyOptionsRequired:
            status == PrivacyOptionsRequirementStatus.required,
      );
    } catch (error) {
      debugPrint('Privacy options status could not be read: $error');
    }
  }

  Future<bool> showPrivacyOptions() async {
    if (!state.privacyOptionsRequired) return true;

    final completer = Completer<bool>();
    try {
      await ConsentForm.showPrivacyOptionsForm((formError) async {
        if (formError != null) {
          debugPrint(
            'Privacy options form error ${formError.errorCode}: '
            '${formError.message}',
          );
        }

        await _refreshPrivacyOptionsRequirement();
        await _initializeSdkIfAllowed();

        if (!completer.isCompleted) {
          completer.complete(formError == null);
        }
      });
    } catch (error) {
      debugPrint('Privacy options form could not be shown: $error');
      if (!completer.isCompleted) completer.complete(false);
    }

    return completer.future;
  }

  void _loadInterstitial() {
    if (!state.ready || _interstitialLoading || _interstitialAd != null) {
      return;
    }

    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdConstants.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialLoading = false;
          debugPrint('Interstitial failed to load: ${error.message}');
        },
      ),
    );
  }

  /// Records a completed scan/generation flow and, only at a natural exit
  /// point, displays an interstitial when frequency and cooldown allow it.
  /// Navigation always continues even if an ad is unavailable or fails.
  Future<void> onCompletedFlowExit(FutureOr<void> Function() onContinue) async {
    if (_completedFlowCount < AdConstants.interstitialEveryCompletedFlows) {
      _completedFlowCount += 1;
    }

    final now = DateTime.now();
    final cooldownPassed = _lastInterstitialAt == null ||
        now.difference(_lastInterstitialAt!) >=
            AdConstants.interstitialCooldown;
    final frequencyReached =
        _completedFlowCount >= AdConstants.interstitialEveryCompletedFlows;
    final ad = _interstitialAd;

    if (!state.ready || !frequencyReached || !cooldownPassed || ad == null) {
      if (state.ready && ad == null) _loadInterstitial();
      await onContinue();
      return;
    }

    _interstitialAd = null;
    _completedFlowCount = 0;
    _lastInterstitialAt = now;

    var continued = false;
    Future<void> continueOnce() async {
      if (continued) return;
      continued = true;
      await onContinue();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (shownAd) async {
        await shownAd.dispose();
        _loadInterstitial();
        await continueOnce();
      },
      onAdFailedToShowFullScreenContent: (shownAd, error) async {
        debugPrint('Interstitial failed to show: ${error.message}');
        await shownAd.dispose();
        _loadInterstitial();
        await continueOnce();
      },
    );

    try {
      await ad.show();
    } catch (error) {
      debugPrint('Interstitial show threw: $error');
      await ad.dispose();
      _loadInterstitial();
      await continueOnce();
    }
  }
}
