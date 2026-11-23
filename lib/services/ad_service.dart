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
  /// AdMob banner ad unit IDs.
  ///
  /// These are Google's public TEST units: they always show a "Test Ad"
  /// banner and never pay. Before release, replace them (and the app IDs in
  /// android/app/src/main/AndroidManifest.xml and ios/Runner/Info.plist)
  /// with the IDs from the Qissora app in the AdMob console.
  static const String androidBannerUnitId =
      'ca-app-pub-3940256099942544/9214589741';
  static const String iosBannerUnitId =
      'ca-app-pub-3940256099942544/2435281174';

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
