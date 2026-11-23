import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob setup for Qissora.
///
/// Qissora is a children's app, so every request is tagged child-directed
/// and capped at a G rating: AdMob then serves only non-personalised,
/// family-safe ads, as Google Play's Families policy requires. The
/// Advertising ID permission is removed in AndroidManifest.xml for the same
/// reason.
///
/// Ads only run on Android and iOS; on the web build they are skipped.
abstract final class AdService {
  /// The "Home banner" unit of the AdMob app "Qissora: Kids Islamic Stories"
  /// (app ID ca-app-pub-4677971083766223~9201927854, set in
  /// AndroidManifest.xml).
  static const String androidBannerUnitId =
      'ca-app-pub-4677971083766223/2800044725';

  /// Google's public test unit for iOS. Ads stay off on iOS (see
  /// [supported]) until an iOS app is added in AdMob and its app ID and
  /// banner unit replace this and the test ID in ios/Runner/Info.plist.
  static const String iosBannerUnitId =
      'ca-app-pub-3940256099942544/2435281174';

  /// Android only for now: there is no AdMob app for iOS yet, and a test
  /// unit must never reach a store build.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static String get bannerUnitId => defaultTargetPlatform == TargetPlatform.iOS
      ? iosBannerUnitId
      : androidBannerUnitId;

  static bool _started = false;

  /// Starts the Mobile Ads SDK once. Never throws.
  static Future<void> init() async {
    if (!supported || _started) return;
    _started = true;
    try {
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          ageRestrictedTreatment: AgeRestrictedTreatment.child,
          maxAdContentRating: MaxAdContentRating.g,
        ),
      );
      await MobileAds.instance.initialize();
    } catch (e) {
      if (kDebugMode) debugPrint('Ads init failed: $e');
    }
  }
}
