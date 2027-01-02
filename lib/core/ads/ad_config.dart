import 'package:flutter/foundation.dart';

/// AdMob ids. The committed code carries no unit id at all: every real unit
/// comes from the build, so a build without ids shows no ads instead of test
/// ads. Five formats, each with its own define:
///
///   --dart-define=ADMOB_BANNER_ANDROID=...
///   --dart-define=ADMOB_BANNER_IOS=...
///   --dart-define=ADMOB_INTERSTITIAL_ANDROID=...
///   --dart-define=ADMOB_INTERSTITIAL_IOS=...
///   --dart-define=ADMOB_REWARDED_ANDROID=...
///   --dart-define=ADMOB_REWARDED_IOS=...
///   --dart-define=ADMOB_APP_OPEN_ANDROID=...
///   --dart-define=ADMOB_APP_OPEN_IOS=...
///   --dart-define=ADMOB_NATIVE_ANDROID=...
///   --dart-define=ADMOB_NATIVE_IOS=...
class AdConfig {
  AdConfig._();

  static const String _bannerAndroid =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String _bannerIos =
      String.fromEnvironment('ADMOB_BANNER_IOS');
  static const String _interstitialAndroid =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID');
  static const String _interstitialIos =
      String.fromEnvironment('ADMOB_INTERSTITIAL_IOS');
  static const String _rewardedAndroid =
      String.fromEnvironment('ADMOB_REWARDED_ANDROID');
  static const String _rewardedIos =
      String.fromEnvironment('ADMOB_REWARDED_IOS');
  static const String _appOpenAndroid =
      String.fromEnvironment('ADMOB_APP_OPEN_ANDROID');
  static const String _appOpenIos =
      String.fromEnvironment('ADMOB_APP_OPEN_IOS');
  static const String _nativeAndroid =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String _nativeIos =
      String.fromEnvironment('ADMOB_NATIVE_IOS');

  /// True on iOS when tracking permission was not granted: request
  /// non-personalized ads only.
  /// Every AdRequest passes the literal `true` so the store-compliance guard can
  /// see it; this stays true because the listing and the privacy policy say the
  /// app shows non-personalized ads only.
  static const bool nonPersonalized = true;

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  /// Age targeting, applied before the SDK is initialised.
  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'T';

  /// Native template factory id registered by the platform side.
  static const String nativeFactoryId = 'mediumTemplate';

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId => _ios ? _bannerIos : _bannerAndroid;
  static String get interstitialUnitId =>
      _ios ? _interstitialIos : _interstitialAndroid;
  static String get rewardedUnitId => _ios ? _rewardedIos : _rewardedAndroid;
  static String get appOpenUnitId => _ios ? _appOpenIos : _appOpenAndroid;
  static String get nativeUnitId => _ios ? _nativeIos : _nativeAndroid;

  static bool get hasBanner => bannerUnitId.isNotEmpty;
  static bool get hasInterstitial => interstitialUnitId.isNotEmpty;
  static bool get hasRewarded => rewardedUnitId.isNotEmpty;
  static bool get hasAppOpen => appOpenUnitId.isNotEmpty;
  static bool get hasNative => nativeUnitId.isNotEmpty;

  /// Kept for the banner widget: true only when a real banner unit exists.
  static bool get isConfigured => hasBanner;

  /// True when at least one format has a real unit id for this build.
  static bool get anyConfigured =>
      hasBanner || hasInterstitial || hasRewarded || hasAppOpen || hasNative;
}
