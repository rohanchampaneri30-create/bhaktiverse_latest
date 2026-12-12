import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // Google AdMob Ad Unit IDs
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-6252156289018144/2653241461'; // Android Production Banner
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716'; // iOS Test Banner
    }
    return '';
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-6252156289018144/7565114802'; // Android Production Interstitial
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910'; // iOS Test Interstitial
    }
    return '';
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-6252156289018144/7522424763'; // Android Production Rewarded
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313'; // iOS Test Rewarded
    }
    return '';
  }

  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoaded = false;

  /// Load Interstitial Ad ahead of time
  void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _isInterstitialAdLoaded = false;
              loadInterstitialAd(); // Preload next
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _isInterstitialAdLoaded = false;
              loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (err) {
          debugPrint('Interstitial Ad failed to load: $err');
          _isInterstitialAdLoaded = false;
        },
      ),
    );
  }

  /// Show Interstitial Ad if loaded
  void showInterstitialAd({VoidCallback? onComplete}) {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
      onComplete?.call();
    } else {
      onComplete?.call();
      loadInterstitialAd();
    }
  }

  /// Load Rewarded Ad ahead of time
  void loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdLoaded = true;
        },
        onAdFailedToLoad: (err) {
          debugPrint('Rewarded Ad failed to load: $err');
          _isRewardedAdLoaded = false;
        },
      ),
    );
  }

  /// Show Rewarded Ad and trigger callback only after the user closes the ad
  void showRewardedAd({
    required Function(RewardItem reward) onEarnedReward,
    VoidCallback? onAdDismissed,
    VoidCallback? onFailed,
  }) {
    if (_isRewardedAdLoaded && _rewardedAd != null) {
      bool userEarnedReward = false;
      RewardItem? earnedRewardItem;

      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _isRewardedAdLoaded = false;
          _rewardedAd = null;
          loadRewardedAd(); // Preload next ad
          if (userEarnedReward && earnedRewardItem != null) {
            onEarnedReward(earnedRewardItem!);
          }
          onAdDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, err) {
          debugPrint('Rewarded Ad failed to show: $err');
          ad.dispose();
          _isRewardedAdLoaded = false;
          _rewardedAd = null;
          loadRewardedAd();
          onFailed?.call();
        },
      );

      _rewardedAd!.show(
        onUserEarnedReward: (adWithoutView, reward) {
          userEarnedReward = true;
          earnedRewardItem = reward;
        },
      );
    } else {
      onFailed?.call();
      loadRewardedAd();
    }
  }

  static int _actionCounter = 0;
  static DateTime? _lastInterstitialTime;

  /// Smart Frequency-Capped Interstitial Ad
  /// Shows an interstitial only every [interval] major actions (e.g. 3) and ensures at least 45 seconds gap
  static void recordActionAndShowInterstitial({int interval = 3, VoidCallback? onComplete}) {
    _actionCounter++;
    final now = DateTime.now();
    final hasEnoughTimePassed = _lastInterstitialTime == null || now.difference(_lastInterstitialTime!).inSeconds >= 45;

    if (_actionCounter >= interval && hasEnoughTimePassed) {
      _actionCounter = 0;
      _lastInterstitialTime = now;
      instance.showInterstitialAd(onComplete: onComplete);
    } else {
      onComplete?.call();
      if (!instance._isInterstitialAdLoaded) {
        instance.loadInterstitialAd();
      }
    }
  }

  // Static Convenience Helpers
  static void loadInterstitial() => instance.loadInterstitialAd();
  static void showInterstitial({VoidCallback? onComplete}) => instance.showInterstitialAd(onComplete: onComplete);
  static void loadRewarded() => instance.loadRewardedAd();
  static void showRewarded({
    required Function(RewardItem reward) onEarnedReward,
    VoidCallback? onAdDismissed,
    VoidCallback? onFailed,
  }) =>
      instance.showRewardedAd(
        onEarnedReward: onEarnedReward,
        onAdDismissed: onAdDismissed,
        onFailed: onFailed,
      );
}

/// Reusable Divine Banner Ad Widget
class BhaktiBannerAd extends StatefulWidget {
  final AdSize adSize;
  const BhaktiBannerAd({super.key, this.adSize = AdSize.banner});

  @override
  State<BhaktiBannerAd> createState() => _BhaktiBannerAdState();
}

class _BhaktiBannerAdState extends State<BhaktiBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    try {
      _bannerAd = BannerAd(
        adUnitId: AdService.bannerAdUnitId,
        request: const AdRequest(),
        size: widget.adSize,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) {
              setState(() => _isLoaded = true);
            }
          },
          onAdFailedToLoad: (ad, err) {
            debugPrint('BannerAd notice: $err');
            ad.dispose();
            _bannerAd = null;
            if (mounted) {
              setState(() => _isLoaded = false);
            }
          },
        ),
      );
      _bannerAd?.load();
    } catch (e) {
      debugPrint('Ad load error: $e');
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoaded && _bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: AdWidget(ad: _bannerAd!),
      );
    }
    return const SizedBox.shrink();
  }
}
