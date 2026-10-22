import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:http/http.dart' as http;

import '../../core/backend_configuration.dart';
import 'play_purchase_gateway.dart' show fullAccessProductId;
import 'purchase_controller.dart';

const appleStoreOwner = 'app-store';
const appleBundleId = 'com.serenaedtech.kaymakam';

abstract interface class AppleStoreClient {
  Stream<List<PurchaseDetails>> get purchases;
  Future<List<ProductDetails>> products();
  Future<bool> buy(ProductDetails product);
  Future<List<PurchaseDetails>> restore();
  Future<void> complete(PurchaseDetails purchase);
}

class FlutterAppleStoreClient implements AppleStoreClient {
  FlutterAppleStoreClient(this.store);
  final InAppPurchase store;

  @override
  Stream<List<PurchaseDetails>> get purchases => store.purchaseStream;

  @override
  Future<List<ProductDetails>> products() async {
    if (!await store.isAvailable()) {
      throw const PurchaseCatalogException(
        PurchaseCatalogIssue.storeUnavailable,
        storeName: 'App Store',
      );
    }
    final result = await store.queryProductDetails({fullAccessProductId});
    if (result.error != null) {
      throw const PurchaseCatalogException(
        PurchaseCatalogIssue.queryFailed,
        storeName: 'App Store',
      );
    }
    return result.productDetails;
  }

  @override
  Future<bool> buy(ProductDetails product) => store.buyNonConsumable(
    purchaseParam: PurchaseParam(productDetails: product),
  );

  @override
  Future<List<PurchaseDetails>> restore() async {
    final batch = Completer<List<PurchaseDetails>>();
    final subscription = purchases.listen(
      (items) {
        if (!batch.isCompleted &&
            (items.isEmpty ||
                items.any((p) => p.status == PurchaseStatus.restored))) {
          batch.complete(items);
        }
      },
      onError: (Object error) {
        if (!batch.isCompleted) batch.completeError(error);
      },
    );
    try {
      await store.restorePurchases();
      // StoreKit sends restored transactions on purchaseStream, including an
      // empty batch. A timeout is an error, never proof of no ownership.
      return await batch.future.timeout(const Duration(seconds: 30));
    } finally {
      await subscription.cancel();
    }
  }

  @override
  Future<void> complete(PurchaseDetails purchase) =>
      store.completePurchase(purchase);
}

abstract interface class AppleTransactionVerifier {
  Future<void> ensureReady();
  Future<VerifiedPurchase> verify(String signedTransaction);
}

class HttpAppleTransactionVerifier implements AppleTransactionVerifier {
  HttpAppleTransactionVerifier(this.config, {http.Client? client})
    : _client = client ?? http.Client();

  final BackendConfiguration config;
  final http.Client _client;
  Uri get _endpoint => Uri.parse(
    '${config.url.replaceFirst(RegExp(r'/$'), '')}/functions/v1/verify-apple-purchase',
  );
  Map<String, String> get _headers => {
    'apikey': config.publishableKey,
    'Content-Type': 'application/json',
  };

  @override
  Future<void> ensureReady() async {
    config.validate();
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
          data['mode'] != 'sandbox' ||
          data['bundleId'] != appleBundleId ||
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
  Future<VerifiedPurchase> verify(String signedTransaction) async {
    await ensureReady();
    final response = await _client
        .post(
          _endpoint,
          headers: _headers,
          body: jsonEncode({
            'productId': fullAccessProductId,
            'signedTransaction': signedTransaction,
          }),
        )
        .timeout(const Duration(seconds: 40));
    return parseAppleVerification(
      response.statusCode,
      jsonDecode(response.body),
      signedTransaction,
    );
  }

  void close() => _client.close();
}

VerifiedPurchase parseAppleVerification(
  int status,
  dynamic data,
  String signedTransaction,
) {
  if (data is! Map ||
      data['signedTransactionHash'] !=
          sha256.convert(utf8.encode(signedTransaction)).toString()) {
    throw StateError('Mismatched Apple transaction');
  }
  if (status == 409 && data['error'] == 'purchase_not_eligible') {
    throw const PurchaseRevokedException();
  }
  final verifiedAt = DateTime.tryParse(data['verifiedAt']?.toString() ?? '');
  final expiresAt = DateTime.tryParse(data['expiresAt']?.toString() ?? '');
  final now = DateTime.now().toUtc();
  if (status != 200 ||
      data['status'] != 'verified' ||
      data['mode'] != 'sandbox' ||
      data['bundleId'] != appleBundleId ||
      data['productId'] != fullAccessProductId ||
      data['transactionId'] is! String ||
      !RegExp(r'^[0-9]+$').hasMatch(data['transactionId'] as String) ||
      verifiedAt == null ||
      expiresAt == null ||
      verifiedAt.isAfter(now.add(const Duration(minutes: 5))) ||
      !expiresAt.isAfter(now) ||
      expiresAt.difference(verifiedAt) > const Duration(hours: 24)) {
    throw StateError('Apple transaction verification failed');
  }
  return VerifiedPurchase(
    owner: appleStoreOwner,
    productId: fullAccessProductId,
    transactionId: data['transactionId'] as String,
    verifiedAt: verifiedAt,
    expiresAt: expiresAt,
  );
}

class ApplePurchaseGateway implements PurchaseGateway, PurchaseUpdateSource {
  ApplePurchaseGateway({required this.store, required this.verifier});

  final AppleStoreClient store;
  final AppleTransactionVerifier verifier;
  final _updates = StreamController<CheckoutResult>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final _products = <String, ProductDetails>{};
  Completer<CheckoutResult>? _checkout;
  Future<void> _queue = Future.value();
  bool _restoring = false;
  bool _pending = false;
  bool _disposed = false;

  @override
  bool get configured => !_disposed;
  @override
  Stream<CheckoutResult> get purchaseUpdates => _updates.stream;

  void _listen() {
    _subscription ??= store.purchases.listen(
      (batch) {
        // restore() owns these events and verifies each transaction once.
        if (_restoring) return;
        _queue = _queue.then((_) async {
          for (final purchase in batch) {
            if (_disposed || purchase.productID != fullAccessProductId) {
              continue;
            }
            try {
              final result = await _process(purchase);
              if (_disposed) continue;
              if (_checkout?.isCompleted == false) _checkout!.complete(result);
              _updates.add(result);
            } catch (error) {
              if (_checkout?.isCompleted == false) {
                _checkout!.completeError(error);
              }
              if (_updates.hasListener) _updates.addError(error);
            }
          }
        });
      },
      onError: (Object error) {
        if (_checkout?.isCompleted == false) _checkout!.completeError(error);
        if (_updates.hasListener) _updates.addError(error);
      },
    );
  }

  Future<CheckoutResult> _process(PurchaseDetails purchase) async {
    switch (purchase.status) {
      case PurchaseStatus.pending:
        _pending = true;
        return const CheckoutResult(CheckoutStatus.pending);
      case PurchaseStatus.canceled:
        _pending = false;
        return const CheckoutResult(CheckoutStatus.canceled);
      case PurchaseStatus.error:
        throw StateError('StoreKit purchase failed');
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        final signed = purchase.verificationData.serverVerificationData;
        if (purchase.verificationData.source != 'app_store' ||
            signed.isEmpty ||
            signed.length > 16384 ||
            RegExp(r'\s').hasMatch(signed)) {
          throw StateError('Missing signed Apple transaction');
        }
        final verified = await verifier.verify(signed);
        if (!verified.validFor(appleStoreOwner, {
          fullAccessProductId,
        }, DateTime.now())) {
          throw StateError('Mismatched Apple verification');
        }
        if (purchase.pendingCompletePurchase) await store.complete(purchase);
        _pending = false;
        return CheckoutResult(CheckoutStatus.verified, verified);
    }
  }

  @override
  Future<List<StoreOffer>> offers() async {
    await verifier.ensureReady();
    _listen();
    final found = await store.products().timeout(const Duration(seconds: 20));
    _products
      ..clear()
      ..addEntries(
        found
            .where((p) => p.id == fullAccessProductId)
            .map((p) => MapEntry(p.id, p)),
      );
    return _products.values
        .map(
          (p) => StoreOffer(
            p.id,
            p.title,
            p.price,
            'Tek seferlik satın alma · Abonelik değildir',
          ),
        )
        .toList();
  }

  @override
  Future<CheckoutResult> buy(String productId, String owner) async {
    if (owner != appleStoreOwner ||
        productId != fullAccessProductId ||
        _checkout != null ||
        _restoring ||
        _pending ||
        !_products.containsKey(productId)) {
      throw StateError('Apple purchase not ready');
    }
    await verifier.ensureReady();
    _listen();
    _checkout = Completer<CheckoutResult>();
    final result = _checkout!.future.timeout(
      const Duration(minutes: 2),
      onTimeout: () => const CheckoutResult(CheckoutStatus.pending),
    );
    _pending = true;
    unawaited(() async {
      try {
        if (!await store.buy(_products[productId]!) &&
            _checkout?.isCompleted == false) {
          _checkout!.complete(const CheckoutResult(CheckoutStatus.canceled));
          _pending = false;
        }
      } catch (error) {
        if (_checkout?.isCompleted == false) _checkout!.completeError(error);
      }
    }());
    try {
      return await result;
    } finally {
      _checkout = null;
    }
  }

  @override
  Future<List<VerifiedPurchase>> restore(String owner) async {
    if (owner != appleStoreOwner || _checkout != null || _restoring) {
      throw StateError('Apple restore not ready');
    }
    await verifier.ensureReady();
    _listen();
    _restoring = true;
    try {
      final items = await store.restore();
      final verified = <VerifiedPurchase>[];
      for (final item in items.where(
        (p) => p.productID == fullAccessProductId,
      )) {
        final result = await _process(item);
        if (result.purchase != null) verified.add(result.purchase!);
      }
      if (items.isEmpty) _pending = false;
      return verified;
    } finally {
      _restoring = false;
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await _subscription?.cancel();
    if (verifier is HttpAppleTransactionVerifier) {
      (verifier as HttpAppleTransactionVerifier).close();
    }
    await _updates.close();
  }
}
