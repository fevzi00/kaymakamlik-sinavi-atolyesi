import 'dart:async';

import 'package:flutter/foundation.dart';

enum PurchasePhase {
  unavailable,
  loading,
  ready,
  purchasing,
  restoring,
  pending,
  error,
}

enum PurchaseReadinessIssue { disabled, unavailable, incompatible }

enum PurchaseCatalogIssue { storeUnavailable, queryFailed }

class PurchaseCatalogException implements Exception {
  const PurchaseCatalogException(this.issue, {this.storeName = 'Google Play'});
  final PurchaseCatalogIssue issue;
  final String storeName;
  String get message => switch (issue) {
    PurchaseCatalogIssue.storeUnavailable =>
      storeName == 'Google Play'
          ? 'Google Play mağaza bağlantısı kurulamadı. Play Store hesabını ve internet bağlantını kontrol et.'
          : '$storeName mağaza bağlantısı kurulamadı. Mağaza hesabını ve internet bağlantını kontrol et.',
    PurchaseCatalogIssue.queryFailed =>
      '$storeName ürün bilgileri alınamadı. Paketleri yeniden yüklemeyi dene.',
  };
}

/// Fixed user-facing messages only; never expose server responses or tokens.
class PurchaseReadinessException implements Exception {
  const PurchaseReadinessException(this.issue);
  final PurchaseReadinessIssue issue;
  String get message => switch (issue) {
    PurchaseReadinessIssue.disabled => 'Satın alma hizmeti şu anda hazır değil. Ödeme başlatılmadı; mevcut içeriklerinle çalışabilirsin.',
    PurchaseReadinessIssue.unavailable => 'Satın alma sunucusuna ulaşılamadı. Ödeme başlatmadan önce internet bağlantını kontrol edip yeniden dene.',
    PurchaseReadinessIssue.incompatible => 'Satın alma yapılandırması uyuşmuyor. Ödeme başlatılmadı; uygulamanın güncel sürümünü kullan.',
  };
}

/// Display data must come from the store, including localized price and period.
class StoreOffer {
  final String id, title, price, terms;
  final String? originalPrice;
  final String? discountPeriod;
  const StoreOffer(
    this.id,
    this.title,
    this.price,
    this.terms, {
    this.originalPrice,
    this.discountPeriod,
  });
}

/// The displayed price could not be confirmed before checkout.
class PurchaseOfferChangedException implements Exception {
  const PurchaseOfferChangedException();
}

/// Only a server-verifying adapter may produce these results in production.
/// This is not a persisted entitlement or authority to unlock study content.
class VerifiedPurchase {
  final String owner, productId, transactionId;
  final DateTime? expiresAt;
  final DateTime? verifiedAt;
  final bool revoked;
  const VerifiedPurchase({
    required this.owner,
    required this.productId,
    required this.transactionId,
    this.expiresAt,
    this.verifiedAt,
    this.revoked = false,
  });

  bool validFor(String user, Set<String> products, DateTime now) =>
      owner == user &&
      products.contains(productId) &&
      transactionId.isNotEmpty &&
      !revoked &&
      (expiresAt == null || expiresAt!.isAfter(now));
}

enum CheckoutStatus { verified, pending, canceled }

/// Definitive server denial, unlike a temporary network/verification failure.
class PurchaseRevokedException implements Exception {
  const PurchaseRevokedException();
}

class CheckoutResult {
  final CheckoutStatus status;
  final VerifiedPurchase? purchase;
  final bool awaitingStoreResponse;
  const CheckoutResult(this.status, [this.purchase])
    : awaitingStoreResponse = false;
  const CheckoutResult.unconfirmed()
    : status = CheckoutStatus.pending,
      purchase = null,
      awaitingStoreResponse = true;
}

class PurchasePendingException implements Exception {
  const PurchasePendingException();
}

/// A future store adapter must verify receipts on the backend before returning
/// verified results, and complete/acknowledge transactions after delivery.
/// Pending payments must be rechecked from the store's transaction stream.
abstract interface class PurchaseGateway {
  bool get configured;
  Future<List<StoreOffer>> offers();
  Future<CheckoutResult> buy(String productId, String owner);
  Future<List<VerifiedPurchase>> restore(String owner);
}

abstract interface class PurchaseUpdateSource {
  Stream<CheckoutResult> get purchaseUpdates;
}

abstract interface class CheckoutResumeSource {
  Future<void> resumeCheckout(String owner);
}

class UnavailablePurchaseGateway implements PurchaseGateway {
  const UnavailablePurchaseGateway();
  @override
  bool get configured => false;
  @override
  Future<List<StoreOffer>> offers() async => const [];
  @override
  Future<CheckoutResult> buy(String productId, String owner) =>
      Future.error(StateError('Store is not configured'));
  @override
  Future<List<VerifiedPurchase>> restore(String owner) =>
      Future.error(StateError('Store is not configured'));
}

class PurchaseController extends ChangeNotifier {
  final PurchaseGateway gateway;
  final String owner;
  final Set<String> productIds;
  final String storeName;
  final DateTime Function() clock;
  PurchaseController({
    required this.gateway,
    required this.owner,
    required Set<String> productIds,
    this.storeName = 'Google Play',
    DateTime Function()? clock,
  }) : productIds = Set.unmodifiable(productIds),
       clock = clock ?? DateTime.now {
    final source = gateway;
    if (source is PurchaseUpdateSource) {
      _updates = (source as PurchaseUpdateSource).purchaseUpdates.listen(
        (result) {
          if (_disposed || busy || !configured) return;
          if (result.status == CheckoutStatus.verified &&
              result.purchase?.validFor(owner, this.productIds, this.clock()) ==
                  true) {
            verifiedPurchase = result.purchase;
            phase = PurchasePhase.ready;
            message = 'Satın alma doğrulandı.';
          } else if (result.status == CheckoutStatus.pending) {
            _uncertainCheckout = result.awaitingStoreResponse;
            phase = PurchasePhase.pending;
            message = _pendingMessage;
          } else if (result.status == CheckoutStatus.canceled) {
            phase = PurchasePhase.ready;
            message = 'Satın alma iptal edildi.';
          } else {
            return;
          }
          _notify();
        },
        onError: (Object error) {
          if (_disposed || (busy && error is! PurchaseRevokedException)) return;
          if (error is PurchaseRevokedException) verifiedPurchase = null;
          message = 'Satın alma doğrulanamadı. Satın alımlarını geri yüklemeyi deneyebilirsin.';
          _notify();
        },
      );
    }
  }
  StreamSubscription<CheckoutResult>? _updates;

  PurchasePhase phase = PurchasePhase.unavailable;
  List<StoreOffer> offers = const [];
  VerifiedPurchase? verifiedPurchase;
  // Product discovery and owned-purchase restoration are separate operations.
  // An empty successful restore must not hide catalog errors/retry controls.
  String? catalogMessage;
  String? message;
  bool _disposed = false;
  bool _uncertainCheckout = false;
  String get _pendingMessage => _uncertainCheckout
      ? 'Google Play’den ödeme sonucu alınamadı. Satın alımları geri yükleyerek sonucu kontrol edebilirsin.'
      : 'Ödeme onayı bekleniyor. İşlemi tekrar başlatmana gerek yok.';

  Future<void> resumeCheckout() async {
    if (_disposed || phase != PurchasePhase.purchasing) return;
    final source = gateway;
    if (source is CheckoutResumeSource) {
      await (source as CheckoutResumeSource).resumeCheckout(owner);
    }
  }

  void restoreCachedAccess(VerifiedPurchase purchase) {
    if (_disposed ||
        verifiedPurchase != null ||
        !purchase.validFor(owner, productIds, clock())) {
      return;
    }
    verifiedPurchase = purchase;
    _notify();
  }

  bool get configured =>
      gateway.configured && owner.isNotEmpty && productIds.isNotEmpty;
  bool get busy => [
    PurchasePhase.loading,
    PurchasePhase.purchasing,
    PurchasePhase.restoring,
  ].contains(phase);
  bool get canBuy =>
      configured &&
      !busy &&
      phase != PurchasePhase.pending &&
      offers.isNotEmpty;
  bool get canRestore => configured && !busy;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (_disposed || busy || phase == PurchasePhase.pending) return;
    message = null;
    catalogMessage = null;
    if (!configured) {
      phase = PurchasePhase.unavailable;
      _notify();
      return;
    }
    phase = PurchasePhase.loading;
    _notify();
    try {
      final found = await gateway.offers();
      if (_disposed) return;
      final seen = <String>{};
      offers = List.unmodifiable(
        found.where(
          (o) =>
              productIds.contains(o.id) &&
              o.price.trim().isNotEmpty &&
              o.terms.trim().isNotEmpty &&
              seen.add(o.id),
        ),
      );
      phase = offers.isEmpty ? PurchasePhase.unavailable : PurchasePhase.ready;
      if (offers.isEmpty) {
        catalogMessage =
            '$storeName bu hesap için satın alınabilir paketi henüz listelemiyor. Ürünün ve satın alma seçeneğinin etkinliğini kontrol et.';
      }
    } catch (error) {
      if (_disposed) return;
      offers = const [];
      phase = PurchasePhase.error;
      catalogMessage = error is PurchaseReadinessException
          ? error.message
          : error is PurchaseCatalogException
          ? error.message
          : 'Paketler yüklenemedi. Yeniden deneyebilirsin.';
    }
    _notify();
  }

  Future<void> buy(String productId) async {
    if (_disposed || !canBuy || !offers.any((o) => o.id == productId)) return;
    phase = PurchasePhase.purchasing;
    message = null;
    _notify();
    try {
      final result = await gateway.buy(productId, owner);
      if (_disposed) return;
      switch (result.status) {
        case CheckoutStatus.pending:
          _uncertainCheckout = result.awaitingStoreResponse;
          phase = PurchasePhase.pending;
          message = _pendingMessage;
        case CheckoutStatus.canceled:
          phase = PurchasePhase.ready;
          message = 'Satın alma iptal edildi.';
        case CheckoutStatus.verified:
          if (result.purchase?.validFor(owner, {productId}, clock()) != true) {
            throw StateError('Purchase verification does not match');
          }
          verifiedPurchase = result.purchase;
          phase = PurchasePhase.ready;
          message = 'Satın alma doğrulandı.';
      }
    } on PurchaseOfferChangedException {
      if (_disposed) return;
      phase = PurchasePhase.ready;
      await load();
      if (_disposed) return;
      message = 'Gösterilen fiyat doğrulanamadı. Güncel fiyatı kontrol edip yeniden deneyebilirsin.';
    } catch (error) {
      if (_disposed) return;
      phase = PurchasePhase.error;
      if (error is PurchaseRevokedException) verifiedPurchase = null;
      message = error is PurchaseReadinessException ? error.message : 'Satın alma doğrulanamadı. İşlem yaptıysan satın alımlarını geri yüklemeyi deneyebilirsin.';
    }
    _notify();
  }

  Future<void> restore() async {
    if (_disposed || !canRestore) return;
    final wasPending = phase == PurchasePhase.pending;
    phase = PurchasePhase.restoring;
    message = null;
    _notify();
    try {
      final restored = await gateway.restore(owner);
      if (_disposed) return;
      final valid = restored.any((p) => p.validFor(owner, productIds, clock()));
      verifiedPurchase = valid
          ? restored.firstWhere((p) => p.validFor(owner, productIds, clock()))
          : null;
      phase = wasPending && !valid && !_uncertainCheckout
          ? PurchasePhase.pending
          : PurchasePhase.ready;
      message = valid
          ? 'Satın alımların doğrulandı.'
          : wasPending && !_uncertainCheckout
          ? 'Bekleyen ödemenin onayı henüz alınamadı.'
          : '$storeName hesabında etkin satın alma bulunamadı.';
      if (valid || _uncertainCheckout) _uncertainCheckout = false;
    } catch (error) {
      if (_disposed) return;
      if (error is PurchaseRevokedException) verifiedPurchase = null;
      if (error is PurchasePendingException) {
        _uncertainCheckout = false;
        phase = PurchasePhase.pending;
        message = _pendingMessage;
        _notify();
        return;
      }
      phase = wasPending ? PurchasePhase.pending : PurchasePhase.error;
      message = error is PurchaseReadinessException
          ? error.message
          : 'Satın alımlar geri yüklenemedi. Daha sonra yeniden dene.';
    }
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_updates?.cancel());
    super.dispose();
  }
}
