import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../../core/backend_configuration.dart';
import 'purchase_controller.dart';

const playPackageName = 'com.serenaedtech.kaymakam';
const fullAccessProductId = 'ksatolye_full_access';
// Internal store context, not a user or a Google account identifier.
const googlePlayOwner = 'google-play';
String currentStoreOwner() => googlePlayOwner;
final _uuid = RegExp(
  r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
  caseSensitive: false,
);

abstract interface class PlayStoreClient {
  Stream<List<PurchaseDetails>> get purchases;
  Future<List<ProductDetails>> products();
  Future<bool> buy(ProductDetails product);
  Future<List<PurchaseDetails>> owned();
}

/// Android only. Ownership comes from Google Play's current store account.
/// No consume operation: Tam Erişim is a permanent, non-consumable purchase.
class FlutterPlayStoreClient implements PlayStoreClient {
  FlutterPlayStoreClient(this.store);

  static const _offersChannel = MethodChannel('$playPackageName/play_offers');
  final InAppPurchase store;

  @override
  Stream<List<PurchaseDetails>> get purchases => store.purchaseStream;

  @override
  Future<List<ProductDetails>> products() async {
    if (!await store.isAvailable()) {
      throw const PurchaseCatalogException(
        PurchaseCatalogIssue.storeUnavailable,
      );
    }
    final response = await store.queryProductDetails({fullAccessProductId});
    if (response.error != null) {
      throw const PurchaseCatalogException(PurchaseCatalogIssue.queryFailed);
    }
    return [
      for (final product in response.productDetails)
        if (product.id == fullAccessProductId)
          await _yearEndDiscount(product) ?? product
        else
          product,
    ];
  }

  Future<_DiscountedPlayProduct?> _yearEndDiscount(ProductDetails base) async {
    final Map<String, Object?>? offer;
    try {
      offer = await _offersChannel
          .invokeMapMethod<String, Object?>('getOneTimeDiscount', {
            'productId': base.id,
          })
          .timeout(const Duration(seconds: 5));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    } on TimeoutException {
      return null;
    }
    if (offer == null) return null;
    final token = offer['offerToken'];
    final price = offer['formattedPrice'];
    final micros = offer['priceMicros'];
    final currency = offer['currencyCode'];
    if (token is! String ||
        token.trim().isEmpty ||
        price is! String ||
        price.trim().isEmpty ||
        micros is! int ||
        micros <= 0 ||
        micros >= (base.rawPrice * 1000000).round() ||
        currency != base.currencyCode) {
      return null;
    }
    return _DiscountedPlayProduct(
      base,
      token,
      price,
      micros,
      _discountPeriod(offer['startTimeMillis'], offer['endTimeMillis']),
    );
  }

  @override
  Future<bool> buy(ProductDetails product) async {
    final ProductDetails? refreshed;
    try {
      final current = await products().timeout(const Duration(seconds: 20));
      refreshed = current.where((entry) => entry.id == product.id).firstOrNull;
    } catch (_) {
      throw const PurchaseOfferChangedException();
    }
    if (refreshed == null ||
        (refreshed is _DiscountedPlayProduct) !=
            (product is _DiscountedPlayProduct) ||
        refreshed.rawPrice != product.rawPrice ||
        refreshed.currencyCode != product.currencyCode ||
        refreshed.price != product.price) {
      throw const PurchaseOfferChangedException();
    }
    final discount = refreshed is _DiscountedPlayProduct ? refreshed : null;
    final launched = await store.buyNonConsumable(
      purchaseParam: GooglePlayPurchaseParam(
        productDetails: discount?.base ?? refreshed,
        offerToken: discount?.offerToken,
      ),
    );
    if (!launched && discount != null) {
      throw const PurchaseOfferChangedException();
    }
    return launched;
  }

  @override
  Future<List<PurchaseDetails>> owned() async {
    final response = await store
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (response.error != null) throw StateError('Restore unavailable');
    return response.pastPurchases;
  }
}

class _DiscountedPlayProduct extends ProductDetails {
  _DiscountedPlayProduct(
    this.base,
    this.offerToken,
    String formattedPrice,
    int priceMicros,
    this.discountPeriod,
  ) : super(
        id: base.id,
        title: base.title,
        description: base.description,
        price: formattedPrice,
        rawPrice: priceMicros / 1000000,
        currencyCode: base.currencyCode,
        currencySymbol: base.currencySymbol,
      );

  final ProductDetails base;
  final String offerToken;
  final String? discountPeriod;
}

String? _discountPeriod(Object? startsAt, Object? endsAt) {
  if (startsAt is! int || endsAt is! int || startsAt >= endsAt) return null;
  const turkeyOffset = Duration(hours: 3);
  final firstDay = DateTime.fromMillisecondsSinceEpoch(
    startsAt,
    isUtc: true,
  ).add(turkeyOffset);
  // Play's end time is exclusive. Midnight on January 1 ends December 31.
  final lastDay = DateTime.fromMillisecondsSinceEpoch(
    endsAt - 1,
    isUtc: true,
  ).add(turkeyOffset);
  String format(DateTime day) =>
      '${day.day.toString().padLeft(2, '0')}.'
      '${day.month.toString().padLeft(2, '0')}.${day.year}';
  return '${format(firstDay)} – ${format(lastDay)}';
}

abstract interface class PlayReceiptVerifier {
  Future<void> ensureReady();
  Future<CheckoutResult> verify(String token, String owner);
}

/// Purchase tokens are bearer credentials obtained from Play Billing. Send
/// them only over TLS to our fixed backend; never create an app/Auth account.
class HttpPlayReceiptVerifier implements PlayReceiptVerifier {
  HttpPlayReceiptVerifier(this.config, {http.Client? client, this.live = false})
    : _client = client ?? http.Client();
  final BackendConfiguration config;
  final bool live;
  final http.Client _client;
  Uri get _endpoint => Uri.parse(
    '${config.url.replaceFirst(RegExp(r'/$'), '')}/functions/v1/verify-play-purchase',
  );
  Map<String, String> get _headers => {
    'apikey': config.publishableKey,
    'Content-Type': 'application/json',
  };

  @override
  Future<void> ensureReady() async {
    config.validate();
    // Do not open Play checkout when receipt verification is switched off.
    // No cache: recheck before each new buy/restore, including after a rollback.
    try {
      final response = await _client
          .get(_endpoint, headers: _headers)
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (response.statusCode == 503 &&
          data is Map &&
          data['error'] == 'purchase_verification_disabled') {
        throw const PurchaseReadinessException(PurchaseReadinessIssue.disabled);
      }
      if (response.statusCode != 200 ||
          data is! Map ||
          data['status'] != 'ready' ||
          data['mode'] != (live ? 'live' : 'test') ||
          data['acceptsRealPurchases'] != live ||
          data['packageName'] != playPackageName ||
          data['productId'] != fullAccessProductId) {
        throw const PurchaseReadinessException(
          PurchaseReadinessIssue.incompatible,
        );
      }
    } on PurchaseReadinessException {
      rethrow;
    } catch (_) {
      throw const PurchaseReadinessException(
        PurchaseReadinessIssue.unavailable,
      );
    }
  }

  @override
  Future<CheckoutResult> verify(String token, String owner) async {
    await ensureReady();
    if (owner != googlePlayOwner) throw StateError('Invalid store context');
    final response = await _client
        .post(
          _endpoint,
          headers: _headers,
          body: jsonEncode({
            'productId': fullAccessProductId,
            'purchaseToken': token,
          }),
        )
        .timeout(const Duration(seconds: 40));
    return parsePlayVerification(
      response.statusCode,
      jsonDecode(response.body),
      owner,
      token: token,
      allowReal: live,
    );
  }

  void close() => _client.close();
}

CheckoutResult parsePlayVerification(
  int status,
  dynamic data,
  String owner, {
  required String token,
  bool allowReal = false,
}) {
  if (owner != googlePlayOwner ||
      data is! Map ||
      data['tokenHash'] != sha256.convert(utf8.encode(token)).toString()) {
    throw StateError('Mismatched purchase token');
  }
  if (status == 202 && data['status'] == 'pending') {
    return const CheckoutResult(CheckoutStatus.pending);
  }
  if (status == 409 && data['error'] == 'purchase_not_eligible') {
    throw const PurchaseRevokedException();
  }
  if (status != 200 ||
      data['status'] != 'verified' ||
      data['productId'] != fullAccessProductId ||
      data['packageName'] != playPackageName ||
      data['acknowledged'] != true ||
      (data['isTest'] != true && !(allowReal && data['isTest'] == false)) ||
      data['transactionId'] is! String ||
      !_uuid.hasMatch(data['transactionId'] as String)) {
    throw StateError('Purchase verification failed');
  }
  final verifiedAt = DateTime.tryParse(data['verifiedAt']?.toString() ?? '');
  final expiresAt = DateTime.tryParse(data['expiresAt']?.toString() ?? '');
  if (allowReal || data['verifiedAt'] != null || data['expiresAt'] != null) {
    final now = DateTime.now().toUtc();
    if (verifiedAt == null ||
        expiresAt == null ||
        verifiedAt.isAfter(now.add(const Duration(minutes: 5))) ||
        !expiresAt.isAfter(now) ||
        !expiresAt.isAfter(verifiedAt) ||
        expiresAt.difference(verifiedAt) > const Duration(hours: 24)) {
      throw StateError('Invalid access period');
    }
  }
  return CheckoutResult(
    CheckoutStatus.verified,
    VerifiedPurchase(
      owner: owner,
      productId: fullAccessProductId,
      transactionId: data['transactionId'] as String,
      verifiedAt: verifiedAt,
      expiresAt: expiresAt,
    ),
  );
}

/// Account-free adapter. Test builds can bind it to the app-scoped runtime.
/// Production construction stays disabled until revocation/access gates
/// and real-device license tests are ready. Server is also test-only.
class PlayPurchaseGateway
    implements PurchaseGateway, PurchaseUpdateSource, CheckoutResumeSource {
  PlayPurchaseGateway({
    required this.store,
    required this.verifier,
    this.currentOwner = currentStoreOwner,
    this.enabled = false,
    this.checkoutTimeout = const Duration(minutes: 2),
    this.checkoutReturnDelay = const Duration(milliseconds: 600),
  });
  final PlayStoreClient store;
  final PlayReceiptVerifier verifier;
  final String? Function() currentOwner;
  final bool enabled;
  final Duration checkoutTimeout;
  final Duration checkoutReturnDelay;
  final _updates = StreamController<CheckoutResult>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Future<void> _queue = Future.value();
  final _verifying = <String, Future<CheckoutResult>>{};
  Map<String, ProductDetails> _products = {};
  Completer<CheckoutResult>? _checkout;
  bool _disposed = false;
  bool _waiting = false;
  bool _restoring = false;
  bool _checkoutLaunched = false;
  Future<void>? _returnRecovery;

  @override
  Future<void> resumeCheckout(String owner) =>
      _returnRecovery ??= _recoverCheckout(owner)
          .whenComplete(() => _returnRecovery = null);

  Future<void> _recoverCheckout(String owner) async {
    final checkout = _checkout;
    bool waiting() =>
        !_disposed &&
        checkout != null &&
        identical(_checkout, checkout) &&
        !checkout.isCompleted;
    if (!waiting() || !_checkoutLaunched) return;
    // Give a native cancellation/purchase event a chance to arrive first.
    await Future<void>.delayed(checkoutReturnDelay);
    if (!waiting()) return;
    try {
      _check(owner);
      final items = await store.owned().timeout(const Duration(seconds: 20));
      if (!waiting()) return;
      if (_verifying.isNotEmpty) {
        await Future.wait(_verifying.values.toList());
        return;
      }
      for (final item in items.where(
        (p) => p.productID == fullAccessProductId,
      )) {
        final result = await _process(item, owner);
        if (waiting()) _emit(result);
        return;
      }
      // An empty response is not proof of cancellation or payment success.
      // Stop the busy UI, keep duplicate checkout blocked, and allow restore.
      if (waiting()) _emit(const CheckoutResult.unconfirmed());
    } catch (_) {
      if (waiting()) _emit(const CheckoutResult.unconfirmed());
    }
  }

  @override
  bool get configured =>
      enabled && !_disposed && currentOwner() == googlePlayOwner;
  @override
  Stream<CheckoutResult> get purchaseUpdates => _updates.stream;

  void _check(String owner) {
    if (!configured || currentOwner() != owner) {
      throw StateError('Store context unavailable');
    }
  }

  void _listen() {
    _subscription ??= store.purchases.listen((batch) {
      _queue = _queue.then((_) async {
        for (final purchase in batch) {
          if (_disposed ||
              !configured ||
              purchase.productID != fullAccessProductId) {
            continue;
          }
          final owner = currentOwner()!;
          try {
            final result = await _process(purchase, owner);
            if (_disposed || currentOwner() != owner) continue;
            _emit(result);
          } catch (error) {
            _fail(error);
          }
        }
      });
    }, onError: (Object _) => _fail());
  }

  void _emit(CheckoutResult result) {
    _waiting = result.status == CheckoutStatus.pending;
    if (_checkout?.isCompleted == false) _checkout!.complete(result);
    if (!_disposed) _updates.add(result);
  }

  void _fail([Object? cause]) {
    if (_disposed) return;
    final error = cause is PurchaseRevokedException
        ? cause
        : StateError('Purchase verification unavailable');
    if (_checkout?.isCompleted == false) _checkout!.completeError(error);
    // A launched transaction may still exist. Restore is allowed, a second buy
    // is blocked until the pending operation has been reconciled.
    if (_updates.hasListener) _updates.addError(error);
  }

  Future<CheckoutResult> _process(
    PurchaseDetails purchase,
    String owner,
  ) async {
    _check(owner);
    switch (purchase.status) {
      case PurchaseStatus.pending:
        return const CheckoutResult(CheckoutStatus.pending);
      case PurchaseStatus.canceled:
        return const CheckoutResult(CheckoutStatus.canceled);
      case PurchaseStatus.error:
        throw StateError('Store purchase failed');
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        final token = purchase.verificationData.serverVerificationData;
        if (token.isEmpty ||
            token.length > 4096 ||
            RegExp(r'\s').hasMatch(token)) {
          throw StateError('Missing purchase token');
        }
        final key = '$owner:$token';
        final future = _verifying.putIfAbsent(
          key,
          () => verifier.verify(token, owner),
        );
        try {
          final result = await future;
          _check(owner);
          if (result.status == CheckoutStatus.verified &&
              result.purchase?.validFor(owner, {
                    fullAccessProductId,
                  }, DateTime.now()) !=
                  true) {
            throw StateError('Mismatched verification');
          }
          // Backend acknowledges only after durable delivery. Do not consume or
          // issue a second client-side acknowledgement with stale purchase data.
          return result;
        } finally {
          if (identical(_verifying[key], future)) _verifying.remove(key);
        }
    }
  }

  @override
  Future<List<StoreOffer>> offers() async {
    if (!configured) return const [];
    final owner = currentOwner()!;
    await verifier.ensureReady();
    _check(owner);
    _listen();
    final found = await store.products().timeout(const Duration(seconds: 20));
    _check(owner);
    _products = {
      for (final p in found)
        if (p.id == fullAccessProductId) p.id: p,
    };
    return _products.values
        .map(
          (p) => StoreOffer(
            p.id,
            p.title,
            p.price,
            'Tek seferlik satın alma · Abonelik değildir',
            originalPrice: p is _DiscountedPlayProduct ? p.base.price : null,
            discountPeriod: p is _DiscountedPlayProduct
                ? p.discountPeriod
                : null,
          ),
        )
        .toList();
  }

  @override
  Future<CheckoutResult> buy(String productId, String owner) async {
    _check(owner);
    await verifier.ensureReady();
    _check(owner);
    final product = _products[productId];
    if (productId != fullAccessProductId ||
        product == null ||
        _checkout != null ||
        _restoring ||
        _waiting) {
      throw StateError('Purchase not ready');
    }
    _listen();
    final checkout = _checkout = Completer<CheckoutResult>();
    _checkoutLaunched = false;
    // Attach timeout/error handling before opening the native purchase screen.
    final resultFuture = _checkout!.future.timeout(
      checkoutTimeout,
      onTimeout: () => const CheckoutResult.unconfirmed(),
    );
    _waiting = true;
    unawaited(() async {
      try {
        final launched = await store.buy(product);
        if (_disposed || !identical(_checkout, checkout)) return;
        _checkoutLaunched = launched;
        if (!launched && !_disposed && _checkout?.isCompleted == false) {
          _emit(const CheckoutResult(CheckoutStatus.canceled));
        }
      } on PurchaseOfferChangedException catch (error) {
        if (identical(_checkout, checkout) && !checkout.isCompleted) {
          _waiting = false;
          checkout.completeError(error);
        }
      } catch (_) {
        if (identical(_checkout, checkout)) _fail();
      }
    }());
    try {
      final result = await resultFuture;
      _check(owner);
      return result;
    } finally {
      _checkout = null;
      _checkoutLaunched = false;
    }
  }

  @override
  Future<List<VerifiedPurchase>> restore(String owner) async {
    _check(owner);
    await verifier.ensureReady();
    _check(owner);
    if (_checkout != null || _restoring) {
      throw StateError('Purchase in progress');
    }
    _restoring = true;
    _listen();
    try {
      final items = await store.owned().timeout(const Duration(seconds: 20));
      _check(owner);
      final verified = <VerifiedPurchase>[];
      var pending = false;
      final matching = items
          .where((p) => p.productID == fullAccessProductId)
          .toList();
      if (matching.isEmpty) _waiting = false;
      for (final item in matching) {
        final result = await _process(item, owner);
        if (result.status == CheckoutStatus.verified) {
          verified.add(result.purchase!);
        }
        if (result.status == CheckoutStatus.pending) pending = true;
        _emit(result);
      }
      if (pending && verified.isEmpty) throw const PurchasePendingException();
      return verified;
    } finally {
      _restoring = false;
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_checkout?.isCompleted == false) {
      _checkout!.completeError(StateError('Gateway disposed'));
    }
    await _subscription?.cancel();
    if (verifier is HttpPlayReceiptVerifier) {
      (verifier as HttpPlayReceiptVerifier).close();
    }
    await _updates.close();
  }
}
