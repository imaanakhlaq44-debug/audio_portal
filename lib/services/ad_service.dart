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

  /// The "Home banner" unit of the iOS AdMob app "Qissora: Kids Islamic
  /// Stories" (app ID ca-app-pub-4677971083766223~9624844508, set in
  /// ios/Runner/Info.plist).
  static const String iosBannerUnitId =
      'ca-app-pub-4677971083766223/5589909926';

  /// Android and iOS; never on the web build.
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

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
