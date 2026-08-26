import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_constants.dart';
import 'ad_service.dart';

class AdaptiveBanner extends ConsumerStatefulWidget {
  const AdaptiveBanner({super.key});

  @override
  ConsumerState<AdaptiveBanner> createState() => _AdaptiveBannerState();
}

class _AdaptiveBannerState extends ConsumerState<AdaptiveBanner> {
  BannerAd? _bannerAd;
  bool _loading = false;
  bool _retryBlocked = false;
  int? _loadedForWidth;
  Timer? _retryTimer;

  @override
  void dispose() {
    _retryTimer?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _load(int width) async {
    if (_loading || width <= 0) return;
    if (_bannerAd != null && _loadedForWidth == width) return;

    _loading = true;
    final oldAd = _bannerAd;
    _bannerAd = null;
    _loadedForWidth = null;
    if (mounted) setState(() {});
    if (oldAd != null) await oldAd.dispose();

    try {
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
      if (!mounted || size == null) {
        _loading = false;
        return;
      }

      final ad = BannerAd(
        adUnitId: AdConstants.bannerAdUnitId,
        request: const AdRequest(),
        size: size,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _loading = false;
              _bannerAd = ad as BannerAd;
              _loadedForWidth = width;
            });
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            if (!mounted) return;
            setState(() {
              _loading = false;
              _blockRetry();
            });
            debugPrint('Banner failed to load: ${error.message}');
          },
        ),
      );

      await ad.load();
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _blockRetry();
        });
      }
      debugPrint('Banner setup failed: $error');
    }
  }

  void _blockRetry() {
    _retryTimer?.cancel();
    _retryBlocked = true;
    _retryTimer = Timer(const Duration(minutes: 1), () {
      if (!mounted) return;
      setState(() => _retryBlocked = false);
    });
  }

  void _disposeCurrentAd() {
    final ad = _bannerAd;
    if (ad == null) return;
    _bannerAd = null;
    _loadedForWidth = null;
    unawaited(ad.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final adsReady = ref.watch(adServiceProvider.select((value) => value.ready));
    if (!adsReady) {
      if (_bannerAd != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(_disposeCurrentAd);
          }
        });
      }
      return const SizedBox.shrink();
    }

    final width = MediaQuery.sizeOf(context).width.truncate();
    if ((_bannerAd == null || _loadedForWidth != width) &&
        !_loading &&
        !_retryBlocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load(width);
      });
    }

    final ad = _bannerAd;
    if (ad == null) return const SizedBox.shrink();

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        bottom: false,
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: Center(child: AdWidget(ad: ad)),
        ),
      ),
    );
  }
}
