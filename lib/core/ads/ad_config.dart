import 'package:flutter/foundation.dart';

/// AdMob IDs. The committed code carries only Google's public test IDs.
/// Real banner unit IDs are supplied at build time with
/// `--dart-define=ADMOB_BANNER_ANDROID=...` and `--dart-define=ADMOB_BANNER_IOS=...`.
/// Without them every build shows test ads. Only the Banner format is used.
class AdConfig {
  AdConfig._();

  static const String _definedBannerAndroid =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String _definedBannerIos =
      String.fromEnvironment('ADMOB_BANNER_IOS');

  /// True on iOS when tracking permission was not granted: request
  /// non-personalized ads only.
  static bool nonPersonalized = true;

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId {
    if (_ios) {
      return _definedBannerIos;
    }
    return _definedBannerAndroid;
  }

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured => bannerUnitId.isNotEmpty;
}
