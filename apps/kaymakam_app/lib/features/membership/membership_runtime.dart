import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/backend_configuration.dart';
import 'app_store_purchase_gateway.dart';
import 'play_purchase_gateway.dart';
import 'purchase_controller.dart';
import 'purchase_cache.dart';
import 'review_access.dart';

/// Store-owned purchases only. No Supabase Auth, anonymous user, email or login.
/// One application-scoped listener reconciles ownership on launch/resume.
class MembershipRuntime extends ChangeNotifier with WidgetsBindingObserver {
  MembershipRuntime({
    required this.gateway,
    this.demoLimitsEnabled = false,
    this.cache,
    this.isLiveBilling = false,
    this.storeOwner = googlePlayOwner,
    this.productId = fullAccessProductId,
    this.storeName = 'Google Play',
    this.isAppleStore = false,
    ReviewAccess? reviewAccess,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       reviewAccess = reviewAccess ?? ReviewAccess() {
    purchases = PurchaseController(
      gateway: gateway,
      owner: storeOwner,
      productIds: {productId},
      storeName: storeName,
      clock: this.clock,
    );
    purchases.addListener(_notify);
    WidgetsBinding.instance.addObserver(this);
  }
  factory MembershipRuntime.forApp() {
    const config = BackendConfiguration.environment;
    const test = bool.fromEnvironment('PLAY_BILLING_TEST_MODE');
    const live = bool.fromEnvironment('PLAY_BILLING_LIVE_MODE');
    const demo = bool.fromEnvironment(
      'DEMO_ACCESS_ENABLED',
      defaultValue: kReleaseMode,
    );
    const appleTest = bool.fromEnvironment('IOS_BILLING_TEST_MODE');
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        appleTest &&
        !test &&
        !live &&
        config.configured &&
        !kIsWeb) {
      try {
        config.validate();
        return MembershipRuntime(
          demoLimitsEnabled: demo,
          storeOwner: appleStoreOwner,
          storeName: 'App Store',
          isAppleStore: true,
          gateway: ApplePurchaseGateway(
            store: FlutterAppleStoreClient(InAppPurchase.instance),
            verifier: HttpAppleTransactionVerifier(config),
          ),
        );
      } catch (_) {
        // Invalid public settings must not enable checkout.
      }
    }
    if ((!test && !live) ||
        (test && live) ||
        !config.configured ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: demo,
      );
    }
    try {
      config.validate();
      return MembershipRuntime(
        demoLimitsEnabled: demo,
        isLiveBilling: live,
        cache: const AndroidPurchaseCache(),
        gateway: PlayPurchaseGateway(
          store: FlutterPlayStoreClient(InAppPurchase.instance),
          verifier: HttpPlayReceiptVerifier(config, live: live),
          enabled: true,
        ),
      );
    } catch (_) {
      return MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: demo,
      );
    }
  }
  final PurchaseGateway gateway;
  final PurchaseCache? cache;
  final bool isLiveBilling;
  final String storeOwner;
  final String productId;
  final String storeName;
  final bool isAppleStore;
  final ReviewAccess reviewAccess;
  bool _reviewLoaded = false;
  Future<bool> activateReviewAccess(String code) async {
    final accepted = await reviewAccess.activate(code);
    if (!_disposed) notifyListeners();
    return accepted;
  }

  Future<void> deactivateReviewAccess() async {
    await reviewAccess.deactivate();
    if (!_disposed) notifyListeners();
  }

  bool _cacheLoaded = false;
  int _receiptRevision = 0;
  Future<void> _cacheWrites = Future.value();
  final bool demoLimitsEnabled;
  final DateTime Function() clock;
  Object? _receipt;
  DateTime? _verifiedAt;
  Timer? _expiry;
  Stopwatch? _leaseClock;
  Duration _leaseDuration = Duration.zero;
  bool _demoPreview = false;
  bool get demoPreview => _demoPreview;
  void setDemoPreview(bool value) {
    if (_disposed || !demoLimitsEnabled || _demoPreview == value) return;
    _demoPreview = value;
    notifyListeners();
  }

  late final PurchaseController purchases;
  bool _disposed = false;
  Future<void>? _refreshing;
  bool get billingAvailable => purchases.configured;
  bool get testBillingAvailable => purchases.configured && !isLiveBilling;
  bool get hasVerifiedTestPurchase =>
      _verifiedAt != null &&
      (_leaseClock?.elapsed ?? Duration.zero) < _leaseDuration &&
      !clock().isBefore(_verifiedAt!) &&
      clock().difference(_verifiedAt!) < const Duration(hours: 24) &&
      purchases.verifiedPurchase?.validFor(storeOwner, {productId}, clock()) ==
          true;
  bool get hasFullStudyAccess =>
      !demoLimitsEnabled ||
      reviewAccess.active ||
      (!_demoPreview && hasVerifiedTestPurchase);
  void _notify() {
    final receipt = purchases.verifiedPurchase;
    if (!identical(_receipt, receipt)) {
      _receiptRevision++;
      _receipt = receipt;
      _verifiedAt = receipt == null ? null : (receipt.verifiedAt ?? clock());
      _expiry?.cancel();
      _leaseClock?.stop();
      _leaseDuration = Duration.zero;
      if (receipt != null) {
        final remaining =
            (receipt.expiresAt ?? _verifiedAt!.add(const Duration(hours: 24)))
                .difference(clock());
        _leaseDuration = remaining;
        _leaseClock = Stopwatch()..start();
        if (remaining > Duration.zero) _expiry = Timer(remaining, _notify);
      }
      if (cache != null) {
        _cacheWrites = _cacheWrites
            .then((_) => cache!.write(receipt))
            .catchError((Object _) {});
      }
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> refresh() {
    if (_disposed) return Future.value();
    return _refreshing ??= _refresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _refresh() async {
    if (!_reviewLoaded) {
      _reviewLoaded = true;
      await reviewAccess.load();
      if (_disposed) return;
      notifyListeners();
    }
    if (!purchases.configured) return;
    if (!_cacheLoaded && cache != null) {
      _cacheLoaded = true;
      final revision = _receiptRevision;
      try {
        final saved = await cache!.read();
        if (_disposed) return;
        if (revision == _receiptRevision &&
            saved != null &&
            saved.verifiedAt != null &&
            saved.expiresAt != null &&
            !clock().isBefore(saved.verifiedAt!) &&
            saved.expiresAt!.difference(saved.verifiedAt!) <=
                const Duration(hours: 24)) {
          purchases.restoreCachedAccess(saved);
        }
      } catch (_) {
        /* Cache failure never grants ownership. */
      }
    }
    await purchases.load();
    if (_disposed) return;
    // Owned non-consumables are queried even if the current catalog is empty.
    // Empty successful restore clears the previous store ownership result.
    if (purchases.canRestore) await purchases.restore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (purchases.phase == PurchasePhase.purchasing) {
        unawaited(purchases.resumeCheckout());
      } else {
        unawaited(refresh());
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _expiry?.cancel();
    _leaseClock?.stop();
    WidgetsBinding.instance.removeObserver(this);
    purchases.removeListener(_notify);
    purchases.dispose();
    if (gateway is PlayPurchaseGateway) {
      unawaited((gateway as PlayPurchaseGateway).dispose());
    }
    if (gateway is ApplePurchaseGateway) {
      unawaited((gateway as ApplePurchaseGateway).dispose());
    }
    super.dispose();
  }
}

class MembershipScope extends InheritedNotifier<MembershipRuntime> {
  const MembershipScope({
    super.key,
    required MembershipRuntime runtime,
    required super.child,
  }) : super(notifier: runtime);
  static MembershipRuntime? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MembershipScope>()?.notifier;
}
