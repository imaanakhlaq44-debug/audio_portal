import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:qissora/services/premium_service.dart';

/// Google Play as the app sees it: it answers restorePurchases by sending
/// this account's active purchases on the purchase stream, or not at all.
class _FakePlay extends InAppPurchasePlatform {
  final _stream = StreamController<List<PurchaseDetails>>.broadcast();

  /// What the next restore sends, or null for a Play that never answers.
  List<PurchaseDetails>? answer = const [];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _stream.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async =>
      ProductDetailsResponse(productDetails: const [], notFoundIDs: const []);

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    if (answer case final list?) _stream.add(list);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {}
}

PurchaseDetails _restored(String productId) => PurchaseDetails(
  productID: productId,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: '',
    source: 'google_play',
  ),
  transactionDate: null,
  status: PurchaseStatus.restored,
);

void main() {
  late _FakePlay play;

  // InAppPurchase installs the real Play the first time it is asked for on
  // Android, so ask for it as another platform before swapping in the fake.
  setUpAll(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });
  setUp(() => InAppPurchasePlatform.instance = play = _FakePlay());

  test('an active subscription unlocks Premium', () async {
    play.answer = [_restored(PremiumService.productId)];
    final premium = PremiumService.forTesting(play: true);

    expect(await premium.restore(), PremiumOutcome.unlocked);
    expect(premium.isSubscribed, isTrue);
  });

  test('Play answering with no subscription ends Premium', () async {
    play.answer = const [];
    final premium = PremiumService.forTesting(play: true)
      ..isPremiumForTesting = true;

    expect(await premium.restore(), PremiumOutcome.nothingToRestore);
    expect(premium.isSubscribed, isFalse);
  });

  test('a subscriber keeps Premium when Play is slow to answer', () async {
    play.answer = null;
    final premium = PremiumService.forTesting(play: true)
      ..isPremiumForTesting = true
      ..restoreWait = const Duration(milliseconds: 50);

    expect(await premium.restore(), PremiumOutcome.unavailable);
    expect(premium.isSubscribed, isTrue);
  });

  group('on iOS', () {
    setUp(() => PremiumService.appleForTesting = true);
    tearDown(() => PremiumService.appleForTesting = null);

    test('an App Store subscription unlocks Premium', () async {
      play.answer = [_restored(PremiumService.appleAnnualId)];
      final premium = PremiumService.forTesting(play: true);

      expect(await premium.restore(), PremiumOutcome.unlocked);
      expect(premium.isSubscribed, isTrue);
    });

    test('codes are not redeemed, and no Google sign-in is asked', () async {
      var askedToSignIn = false;
      final premium = PremiumService.forTesting()
        ..codeSignInForTesting = () async {
          askedToSignIn = true;
          return 'token';
        };

      expect(await premium.redeemCode('ANY-CODE'), CodeOutcome.failed);
      expect(askedToSignIn, isFalse);
    });
  });

  test('a late answer still counts', () async {
    play.answer = null;
    final premium = PremiumService.forTesting(play: true);
    final result = premium.restore();
    // Play's list arrives some time after restorePurchases has returned.
    await Future<void>.delayed(const Duration(milliseconds: 10));
    play._stream.add([_restored(PremiumService.productId)]);

    expect(await result, PremiumOutcome.unlocked);
    expect(premium.isSubscribed, isTrue);
  });
}
