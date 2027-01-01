import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Fullscreen ad formats: app open, interstitial and rewarded.
///
/// The banner lives in its own widget. Consent and `MobileAds.initialize()`
/// happen in `main.dart` before [init] is called. Every format is best effort:
/// a missing unit id, a failed load or a pro user means nothing is shown, and
/// callers carry on as if the ad had closed.
class AdService {
  AdService._();

  /// Mirrors the billing state. When true nothing is loaded or shown.
  static final ValueNotifier<bool> pro = ValueNotifier<bool>(false);

  static bool _initialized = false;
  static bool _isAdShowing = false;
  static bool _observerAdded = false;

  static InterstitialAd? _interstitial;
  static RewardedAd? _rewarded;
  static AppOpenAd? _appOpen;

  static bool _loadingInterstitial = false;
  static bool _loadingRewarded = false;
  static bool _loadingAppOpen = false;

  static int _interstitialDelay = 2;
  static int _rewardedDelay = 2;
  static int _appOpenDelay = 2;

  static DateTime? _appOpenLoadedAt;
  static DateTime? _pausedAt;
  static DateTime? _lastFullScreenDismissedAt;
  static DateTime? _lastInterstitialAt;

  /// Interstitials are shown at natural breaks only, at most this often.
  static const Duration interstitialGap = Duration(seconds: 150);

  /// Google requires a pause between a fullscreen ad closing and an app open ad.
  static const Duration fullScreenCooldown = Duration(seconds: 30);

  /// App open ads expire four hours after they load.
  static const Duration appOpenLifetime = Duration(hours: 4);

  /// A return from the background shorter than this shows no app open ad.
  static const Duration resumeThreshold = Duration(seconds: 15);

  static bool get initialized => _initialized;
  static bool get isAdShowing => _isAdShowing;

  /// Loads the fullscreen formats and starts watching the app lifecycle.
  /// Call after consent and `MobileAds.initialize()`.
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    if (pro.value) return;
    _loadInterstitial();
    _loadRewarded();
    _loadAppOpen();
    if (!_observerAdded) {
      WidgetsBinding.instance.addObserver(_AdLifecycleObserver());
      _observerAdded = true;
    }
  }

  static void setPremium(bool value) {
    pro.value = value;
    if (value) {
      _interstitial?.dispose();
      _interstitial = null;
      _rewarded?.dispose();
      _rewarded = null;
      _appOpen?.dispose();
      _appOpen = null;
    }
  }

  static bool get _blocked => pro.value || _isAdShowing;

  static bool get _coolingDown {
    final last = _lastFullScreenDismissedAt;
    return last != null &&
        DateTime.now().difference(last) < fullScreenCooldown;
  }

  static void _dismissed() {
    _lastFullScreenDismissedAt = DateTime.now();
    _isAdShowing = false;
  }

  // ── App open ──

  static void _loadAppOpen() {
    if (_blocked || _loadingAppOpen || _appOpen != null) return;
    if (!AdConfig.hasAppOpen) return;
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenUnitId,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
          _loadingAppOpen = false;
          _appOpenDelay = 2;
        },
        onAdFailedToLoad: (error) {
          _loadingAppOpen = false;
          _appOpen = null;
          debugPrint('App open failed: $error');
          Future<void>.delayed(Duration(seconds: _appOpenDelay), _loadAppOpen);
          _appOpenDelay = (_appOpenDelay * 2).clamp(2, 64);
        },
      ),
    );
  }

  /// Shows an app open ad on cold start or on a return from the background.
  static void showAppOpenOnResume() {
    if (_blocked || _coolingDown) return;
    final loadedAt = _appOpenLoadedAt;
    final expired = loadedAt == null ||
        DateTime.now().difference(loadedAt) > appOpenLifetime;
    final ad = _appOpen;
    if (ad == null || expired) {
      if (expired) {
        _appOpen?.dispose();
        _appOpen = null;
        _appOpenLoadedAt = null;
        _loadAppOpen();
      }
      return;
    }
    _isAdShowing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _appOpen = null;
        _appOpenLoadedAt = null;
        _dismissed();
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _appOpen = null;
        _appOpenLoadedAt = null;
        _dismissed();
        _loadAppOpen();
      },
    );
    ad.show();
  }

  // ── Interstitial ──

  static void _loadInterstitial() {
    if (_blocked || _loadingInterstitial || _interstitial != null) return;
    if (!AdConfig.hasInterstitial) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _loadingInterstitial = false;
          _interstitialDelay = 2;
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          _interstitial = null;
          debugPrint('Interstitial failed: $error');
          Future<void>.delayed(
              Duration(seconds: _interstitialDelay), _loadInterstitial);
          _interstitialDelay = (_interstitialDelay * 2).clamp(2, 64);
        },
      ),
    );
  }

  /// Shows an interstitial at a natural break. [onClosed] runs in every case,
  /// so the caller's flow never depends on an ad being available.
  static void showInterstitial({VoidCallback? onClosed}) {
    if (_blocked || _coolingDown) {
      onClosed?.call();
      return;
    }
    final last = _lastInterstitialAt;
    if (last != null && DateTime.now().difference(last) < interstitialGap) {
      onClosed?.call();
      return;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      onClosed?.call();
      return;
    }
    _isAdShowing = true;
    _lastInterstitialAt = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitial = null;
        _dismissed();
        _loadInterstitial();
        onClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitial = null;
        _dismissed();
        _loadInterstitial();
        onClosed?.call();
      },
    );
    ad.show();
  }

  // ── Rewarded ──

  static void _loadRewarded() {
    if (_blocked || _loadingRewarded || _rewarded != null) return;
    if (!AdConfig.hasRewarded) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _loadingRewarded = false;
          _rewardedDelay = 2;
        },
        onAdFailedToLoad: (error) {
          _loadingRewarded = false;
          _rewarded = null;
          debugPrint('Rewarded failed: $error');
          Future<void>.delayed(
              Duration(seconds: _rewardedDelay), _loadRewarded);
          _rewardedDelay = (_rewardedDelay * 2).clamp(2, 64);
        },
      ),
    );
  }

  static bool get rewardedReady => _rewarded != null && !pro.value;

  /// Shows a rewarded ad the user asked for. [onReward] runs only when the user
  /// earned it; [onFailed] runs when no ad could be shown.
  static void showRewarded({
    required VoidCallback onReward,
    VoidCallback? onFailed,
  }) {
    if (_blocked) {
      onFailed?.call();
      return;
    }
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      onFailed?.call();
      return;
    }
    _isAdShowing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewarded = null;
        _dismissed();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewarded = null;
        _dismissed();
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (ad, reward) => onReward());
  }

  /// Opens the AdMob inspector; wired to the version row in settings.
  static void openInspector() {
    MobileAds.instance.openAdInspector((error) {
      if (error != null) debugPrint('Ad inspector: ${error.message}');
    });
  }
}

/// Keeps the app open ad honest: it only appears after a real return from the
/// background, never on top of the first screen the user lands on.
class _AdLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      AdService._pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final paused = AdService._pausedAt;
      AdService._pausedAt = null;
      if (paused == null) return;
      if (DateTime.now().difference(paused) < AdService.resumeThreshold) {
        return;
      }
      AdService.showAppOpenOnResume();
    }
  }
}
