import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../models/story.dart';
import '../models/story_data.dart';
import 'storage_service.dart';
import 'access_code_api.dart';

/// How redeeming a VIP or school code ended.
enum CodeOutcome {
  unlocked,

  /// The parent backed out of signing in.
  cancelled,
  invalid,
  used,
  full,
  trialUsed,
  expired,
  tooManyTries,
  offline,
  failed,
}

/// How a purchase or restore ended.
enum PremiumOutcome {
  unlocked,
  cancelled,

  /// Google Play took the order but is still waiting for the money, e.g. a
  /// cash or bank payment. Premium unlocks by itself once it clears.
  pending,
  nothingToRestore,

  /// Signed in with Google, but this Google Play account has no
  /// subscription yet.
  signedIn,

  /// Google Play is not reachable here (no Play Store, offline, or the
  /// subscription is not published yet).
  unavailable,
  failed,
}

/// One way to pay for Premium, as Google Play prices it for this listener.
class PremiumPlan {
  final String basePlanId;

  /// Formatted by Google Play in the listener's own currency, e.g. "Rs 299".
  final String price;
  final double rawPrice;
  final String currencyCode;
  final ProductDetails details;

  const PremiumPlan({
    required this.basePlanId,
    required this.price,
    required this.rawPrice,
    required this.currencyCode,
    required this.details,
  });

  bool get isAnnual => basePlanId == PremiumService.annualPlanId;
}

/// Ads on or off, and the Google Play subscription behind it.
///
/// Every story is free for everyone. The app shows ads; "Premium" is now the
/// "Remove ads" upgrade, which hides them. The rules live here so the
/// player, the tiles and the ad slots all agree.
///
/// Premium is the `qissora` subscription in Google Play, bought after the
/// parent signs in with Google. What Play reports is cached, so a subscriber
/// who opens the app offline keeps Premium until Play can be asked again.
///
/// A code opens Premium too: a VIP code for a year, a school code for a
/// month, from the day it is redeemed. Codes are checked by our own server
/// (api/) and kept apart from what Play reports, so that Play finding no
/// subscription does not switch them off.
class PremiumService extends ChangeNotifier {
  PremiumService._() : _live = true, _play = true;

  /// A service with no Play Store or Google account behind it, for tests.
  @visibleForTesting
  PremiumService.forTesting({bool play = false}) : _live = false, _play = play;

  static final PremiumService instance = PremiumService._();

  /// The subscription's product ID in Play Console.
  static const String productId = 'qissora';
  static const String monthlyPlanId = 'monthly';
  static const String annualPlanId = 'annual';

  /// The two auto-renewable subscriptions in App Store Connect, in one
  /// subscription group. The App Store has no base plans, so each period is
  /// a product of its own.
  static const String appleMonthlyId = 'qissora_monthly';
  static const String appleAnnualId = 'qissora_annual';

  /// Forces the Apple path on or off, for tests.
  @visibleForTesting
  static bool? appleForTesting;

  /// Whether this is an iPhone or iPad, where Premium is bought through the
  /// App Store with no Google account, and codes are not offered.
  static bool get isApple =>
      appleForTesting ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  /// The store that takes the payment, as parents know it.
  static String get storeName => isApple ? 'the App Store' : 'Google Play';

  /// Whether [id] is one of Qissora's "Remove ads" subscriptions.
  static bool _isOurs(String id) =>
      id == productId || id == appleMonthlyId || id == appleAnnualId;

  /// The OAuth web client of the Firebase project (qissora-22c32). Android
  /// sign-in needs it; it is an identifier, not a secret.
  static const String _serverClientId =
      '142720400050-m3tgskacv3te4ledpb5nrml02cnk2va8'
      '.apps.googleusercontent.com';

  final bool _live;

  /// Whether Google Play is asked at all. Tests turn it on with a fake Play.
  final bool _play;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  Completer<PremiumOutcome>? _pendingPurchase;
  Completer<void>? _restoreAnswer;
  bool _sawActiveSubscription = false;

  /// How long to wait for Play to list this account's subscriptions before
  /// leaving Premium as it was.
  @visibleForTesting
  Duration restoreWait = const Duration(seconds: 15);

  bool _signInReady = false;

  /// What Google Play last reported.
  bool _subscribed = false;
  bool get isSubscribed => _subscribed;

  /// Premium through a Google Play subscription or a live code.
  bool get isPremium => _subscribed || hasCode;

  /// The server codes are redeemed against.
  AccessCodeApi codeApi = HttpAccessCodeApi();

  /// What "now" is when deciding whether a code has ended.
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  /// Stands in for Google sign-in when redeeming a code in tests, returning
  /// an ID token or null for a parent who backed out.
  @visibleForTesting
  Future<String?> Function()? codeSignInForTesting;

  CodeGrant? _code;

  /// A code redeemed on this phone that has not ended yet.
  bool get hasCode => _code != null && clock().isBefore(_code!.expiresAt);

  /// What this phone's live code is: VIP or a school trial.
  CodeKind? get codeKind => hasCode ? _code!.kind : null;

  /// When this phone's code ends, or null without a live one.
  DateTime? get codeUntil => hasCode ? _code!.expiresAt : null;

  /// Whole days until this phone's code ends, or null without a live one.
  int? get codeDaysLeft => codeUntil?.difference(clock()).inDays;

  String? _accountEmail;

  /// The Google account a parent signed in with, if any.
  String? get accountEmail => _accountEmail;
  bool get isSignedIn => _accountEmail != null;

  List<PremiumPlan> _plans = const [];

  /// The plans Google Play offers this listener, cheapest period first.
  /// Empty until Play answers, or when it cannot be reached.
  List<PremiumPlan> get plans => _plans;

  /// Sets the entitlement directly, for tests.
  @visibleForTesting
  set isPremiumForTesting(bool value) => _setPremium(value, persist: false);

  @visibleForTesting
  set plansForTesting(List<PremiumPlan> value) {
    _plans = value;
    notifyListeners();
  }

  // ------------------------------------------------------------------
  // Access rules
  // ------------------------------------------------------------------

  /// The one episode of each series free listeners can start.
  bool isPreview(Story story) {
    final episodes = StoryData.seriesOf(story)?.episodes;
    return episodes != null &&
        episodes.isNotEmpty &&
        episodes.first.id == story.id;
  }

  /// Qissora is free: every story plays in full for everyone. Premium now
  /// only means "no ads" (see [adFree]). Kept as a method so the player,
  /// tiles and Bedtime keep one place to ask.
  bool isLocked(Story story) => false;

  /// No preview cut-off any more: every story plays to the end.
  Duration? previewEnd(Story story, {Duration duration = Duration.zero}) =>
      null;

  /// Whether ads are hidden: a "Remove ads" purchase or a live VIP/school
  /// code.
  bool get adFree => isPremium;

  // ------------------------------------------------------------------
  // Google Play
  // ------------------------------------------------------------------

  /// Restores the cached state, then asks Google Play for prices and for any
  /// subscription this Play account already has. Call once at startup; it
  /// never throws and never shows UI.
  Future<void> init() async {
    _subscribed = StorageService.getCachedPremium();
    _accountEmail = StorageService.getAccountEmail();
    _code = StorageService.getAccessCode();
    if (!_live) return;
    notifyListeners();
    unawaited(refreshCode());

    try {
      if (!await _connect()) return;
      await _refreshFromPlay();
    } catch (e) {
      // Offline or Play Services missing: the cached state stands.
      if (kDebugMode) debugPrint('Premium init failed: $e');
    }
  }

  /// Listens to Play and loads the plans, if Play is reachable. Safe to call
  /// again after a failed start, e.g. when the phone was offline.
  Future<bool> _connect() async {
    final iap = InAppPurchase.instance;
    if (!await iap.isAvailable()) return false;
    _purchaseSub ??= iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) {
        if (kDebugMode) debugPrint('purchaseStream error: $e');
      },
    );
    if (_plans.isEmpty) await _loadPlans();
    return true;
  }

  Future<void> _loadPlans() async {
    if (isApple) return _loadApplePlans();
    final response = await InAppPurchase.instance.queryProductDetails({
      productId,
    });
    final plans = <PremiumPlan>[];
    for (final d in response.productDetails) {
      if (d is! GooglePlayProductDetails) continue;
      final index = d.subscriptionIndex;
      final offers = d.productDetails.subscriptionOfferDetails;
      if (index == null || offers == null) continue;
      final offer = offers[index];
      // Base plans only; promotional offers would show a trial price here.
      if (offer.offerId != null) continue;
      if (offer.basePlanId != monthlyPlanId &&
          offer.basePlanId != annualPlanId) {
        continue;
      }
      plans.add(
        PremiumPlan(
          basePlanId: offer.basePlanId,
          price: d.price,
          rawPrice: d.rawPrice,
          currencyCode: d.currencyCode,
          details: d,
        ),
      );
    }
    _keepPlans(plans);
  }

  /// The App Store's two products, priced by Apple for this listener.
  Future<void> _loadApplePlans() async {
    final response = await InAppPurchase.instance.queryProductDetails({
      appleMonthlyId,
      appleAnnualId,
    });
    _keepPlans([
      for (final d in response.productDetails)
        PremiumPlan(
          basePlanId: d.id == appleAnnualId ? annualPlanId : monthlyPlanId,
          price: d.price,
          rawPrice: d.rawPrice,
          currencyCode: d.currencyCode,
          details: d,
        ),
    ]);
  }

  void _keepPlans(List<PremiumPlan> plans) {
    plans.sort((a, b) => a.isAnnual == b.isAnnual ? 0 : (a.isAnnual ? 1 : -1));
    _plans = plans;
    notifyListeners();
  }

  /// Asks Play which subscriptions this account holds. Play only reports
  /// active ones, so an answer without one means Premium has lapsed.
  ///
  /// Play throws when it cannot answer, and otherwise sends its list on the
  /// purchase stream, empty or not. Premium is only taken away once that list
  /// has arrived: a slow phone or network that keeps it waiting must not lock
  /// a paying family out, so waiting too long throws like any other failure
  /// to reach Play, and the cached state stands.
  Future<bool> _refreshFromPlay() async {
    _sawActiveSubscription = false;
    final answer = _restoreAnswer = Completer<void>();
    try {
      await InAppPurchase.instance.restorePurchases();
      await answer.future.timeout(restoreWait);
    } finally {
      if (identical(_restoreAnswer, answer)) _restoreAnswer = null;
    }
    if (!_sawActiveSubscription && _subscribed) {
      _setPremium(false);
    }
    return _sawActiveSubscription;
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    // Play's answer to restorePurchases is one batch of restored purchases,
    // or an empty one. A batch from a purchase in progress is not that answer.
    final restoreAnswer = _restoreAnswer;
    if (restoreAnswer != null &&
        !restoreAnswer.isCompleted &&
        purchases.every((p) => p.status == PurchaseStatus.restored)) {
      if (purchases.any((p) => _isOurs(p.productID))) {
        _sawActiveSubscription = true;
      }
      restoreAnswer.complete();
    }
    for (final p in purchases) {
      if (!_isOurs(p.productID)) continue;
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _sawActiveSubscription = true;
          _setPremium(true);
          _finish(PremiumOutcome.unlocked);
        case PurchaseStatus.pending:
          _finish(PremiumOutcome.pending);
        case PurchaseStatus.canceled:
          _finish(PremiumOutcome.cancelled);
        case PurchaseStatus.error:
          if (kDebugMode) debugPrint('Purchase error: ${p.error}');
          _finish(PremiumOutcome.failed);
      }
      // Acknowledges the purchase. Google refunds any subscription left
      // unacknowledged for three days.
      if (p.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(p);
        } catch (e) {
          if (kDebugMode) debugPrint('completePurchase failed: $e');
        }
      }
    }
  }

  void _finish(PremiumOutcome outcome) {
    final pending = _pendingPurchase;
    if (pending != null && !pending.isCompleted) pending.complete(outcome);
  }

  void _setPremium(bool value, {bool persist = true}) {
    if (persist && _live) StorageService.setCachedPremium(value);
    if (value == _subscribed) return;
    _subscribed = value;
    notifyListeners();
  }

  // ------------------------------------------------------------------
  // VIP and school codes
  // ------------------------------------------------------------------

  /// Redeems a VIP or school code for the Google account the parent signs
  /// in with. The redemption then belongs to that account, on any phone it
  /// signs in on.
  Future<CodeOutcome> redeemCode(String code) async {
    // Codes need a Google account, and on iOS ads-free access must be bought
    // through the App Store, so the Parents area does not offer them there.
    if (isApple) return CodeOutcome.failed;
    final String? idToken;
    try {
      idToken = await _codeIdToken();
    } catch (_) {
      return CodeOutcome.failed;
    }
    if (idToken == null) return CodeOutcome.cancelled;
    try {
      final grant = await codeApi.redeem(code.trim(), idToken);
      // A school trial entered by a VIP family must not cut its year short.
      final current = codeUntil;
      if (current == null || grant.expiresAt.isAfter(current)) {
        await _keepCode(grant);
      }
      return CodeOutcome.unlocked;
    } on AccessCodeException catch (e) {
      return switch (e.kind) {
        CodeError.invalid => CodeOutcome.invalid,
        CodeError.used => CodeOutcome.used,
        CodeError.full => CodeOutcome.full,
        CodeError.trialUsed => CodeOutcome.trialUsed,
        CodeError.expired => CodeOutcome.expired,
        CodeError.tooManyTries => CodeOutcome.tooManyTries,
        CodeError.offline => CodeOutcome.offline,
        CodeError.failed => CodeOutcome.failed,
      };
    } catch (_) {
      return CodeOutcome.failed;
    }
  }

  /// Asks the server whether this phone's code still stands, so a revoked
  /// code stops working. Keeps it as it is when the server can't be asked.
  Future<void> refreshCode() async {
    final ticket = _code?.ticket;
    if (ticket == null) return;
    try {
      final grant = await codeApi.check(ticket);
      if (grant == null) {
        await _clearCode();
      } else {
        await _keepCode(grant);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Code check failed: $e');
    }
  }

  /// Brings back a code this Google account redeemed on another phone.
  Future<bool> _restoreCode(GoogleSignInAccount account) async {
    final idToken = account.authentication.idToken;
    if (idToken == null) return false;
    try {
      final grant = await codeApi.restore(idToken);
      if (grant == null) return false;
      await _keepCode(grant);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Code restore failed: $e');
      return false;
    }
  }

  Future<String?> _codeIdToken() async {
    if (codeSignInForTesting case final signIn?) return signIn();
    if (!_live) return null;
    final account = await _signIn();
    if (account == null) return null;
    return account.authentication.idToken ??
        (throw StateError('Google gave no ID token'));
  }

  Future<void> _keepCode(CodeGrant grant) async {
    _code = grant;
    await StorageService.setAccessCode(grant);
    notifyListeners();
  }

  Future<void> _clearCode() async {
    if (_code == null) return;
    _code = null;
    await StorageService.clearAccessCode();
    notifyListeners();
  }

  // ------------------------------------------------------------------
  // Google account
  // ------------------------------------------------------------------

  /// Signs a parent in with Google, returning null if they backed out.
  Future<GoogleSignInAccount?> _signIn() async {
    final google = GoogleSignIn.instance;
    if (!_signInReady) {
      await google.initialize(serverClientId: _serverClientId);
      _signInReady = true;
    }
    try {
      final account = await google.authenticate();
      _accountEmail = account.email;
      await StorageService.setAccountEmail(account.email);
      notifyListeners();
      return account;
    } on GoogleSignInException catch (e) {
      if (kDebugMode) debugPrint('Google sign-in: ${e.code} ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// Signs a parent in with Google from the Parents area, then checks Google
  /// Play for a subscription, so a family on a new phone gets Premium back
  /// in one step.
  Future<PremiumOutcome> signIn() async {
    // No Google sign-in on iOS: the App Store account carries the purchase.
    if (!_live || isApple) return PremiumOutcome.unavailable;
    final GoogleSignInAccount? account;
    try {
      account = await _signIn();
    } catch (_) {
      return PremiumOutcome.failed;
    }
    if (account == null) return PremiumOutcome.cancelled;
    final codeBack = await _restoreCode(account);
    final outcome = await restore();
    if (codeBack && outcome != PremiumOutcome.unlocked) {
      return PremiumOutcome.unlocked;
    }
    return outcome == PremiumOutcome.nothingToRestore
        ? PremiumOutcome.signedIn
        : outcome;
  }

  /// Signs out of Google. Premium stays: it belongs to the Google Play
  /// account on this phone, not to this sign-in.
  Future<void> signOut() async {
    if (_live && _signInReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    _accountEmail = null;
    await StorageService.setAccountEmail(null);
    notifyListeners();
  }

  /// Removes the Google account from the app and revokes its access. The
  /// subscription itself is cancelled in Google Play, not here.
  ///
  /// It also deletes any VIP or school code record our server holds for the
  /// account, which needs a fresh Google sign-in to prove whose it is. Returns
  /// false when that record could not be deleted: offline, or the parent
  /// backed out of the sign-in. The phone is cleared either way.
  Future<bool> deleteAccount() async {
    var forgotten = true;
    if (!isApple && (isSignedIn || _code != null)) {
      try {
        final idToken = await _codeIdToken();
        if (idToken == null) {
          forgotten = false;
        } else {
          await codeApi.forget(idToken);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Code forget failed: $e');
        forgotten = false;
      }
    }
    if (_live && !isApple) {
      try {
        if (!_signInReady) {
          await GoogleSignIn.instance.initialize(
            serverClientId: _serverClientId,
          );
          _signInReady = true;
        }
        await GoogleSignIn.instance.disconnect();
      } catch (_) {}
    }
    await _clearCode();
    await signOut();
    return forgotten;
  }

  // ------------------------------------------------------------------
  // Buying
  // ------------------------------------------------------------------

  /// Signs in with Google, then buys [plan] through Google Play. On iOS it
  /// buys straight through the App Store, with no Google account.
  Future<PremiumOutcome> subscribe([PremiumPlan? plan]) async {
    if (!_live) return PremiumOutcome.unavailable;
    try {
      if (!await _connect()) return PremiumOutcome.unavailable;
    } catch (_) {
      return PremiumOutcome.unavailable;
    }
    final chosen = plan ?? (_plans.isEmpty ? null : _plans.last);
    if (chosen == null) return PremiumOutcome.unavailable;
    if (_pendingPurchase != null && !_pendingPurchase!.isCompleted) {
      return _pendingPurchase!.future;
    }

    if (isApple) {
      final completer = _pendingPurchase = Completer<PremiumOutcome>();
      try {
        final started = await InAppPurchase.instance.buyNonConsumable(
          purchaseParam: PurchaseParam(productDetails: chosen.details),
        );
        if (!started) _finish(PremiumOutcome.failed);
      } catch (e) {
        if (kDebugMode) debugPrint('App Store purchase failed: $e');
        _finish(PremiumOutcome.failed);
      }
      return completer.future;
    }

    final GoogleSignInAccount? account;
    try {
      account = await _signIn();
    } catch (_) {
      return PremiumOutcome.failed;
    }
    if (account == null) return PremiumOutcome.cancelled;

    final completer = _pendingPurchase = Completer<PremiumOutcome>();
    try {
      final started = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: GooglePlayPurchaseParam(
          productDetails: chosen.details,
          // Ties the order to this Google account without handing Play the
          // account ID itself; the server checks it when verifying.
          applicationUserName: sha256
              .convert(utf8.encode(account.id))
              .toString(),
        ),
      );
      if (!started) _finish(PremiumOutcome.failed);
    } catch (e) {
      if (kDebugMode) debugPrint('buyNonConsumable failed: $e');
      _finish(PremiumOutcome.failed);
    }
    return completer.future;
  }

  /// Looks for a subscription this Google Play account already has.
  Future<PremiumOutcome> restore() async {
    if (!_play) return PremiumOutcome.unavailable;
    try {
      if (!await _connect()) return PremiumOutcome.unavailable;
      return await _refreshFromPlay()
          ? PremiumOutcome.unlocked
          : PremiumOutcome.nothingToRestore;
    } catch (_) {
      return PremiumOutcome.unavailable;
    }
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}
