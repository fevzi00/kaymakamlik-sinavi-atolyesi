import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kaymakam_app/core/backend_configuration.dart';
import 'package:kaymakam_app/features/membership/app_store_purchase_gateway.dart';
import 'package:kaymakam_app/features/membership/play_purchase_gateway.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';

const signed = 'header.payload.signature';
const transaction = '123456789';

PurchaseDetails receipt(PurchaseStatus status, {String source = 'app_store'}) =>
    PurchaseDetails(
      productID: fullAccessProductId,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: signed,
        source: source,
      ),
      transactionDate: null,
      status: status,
    );

class FakeAppleStore implements AppleStoreClient {
  final events = StreamController<List<PurchaseDetails>>.broadcast();
  List<PurchaseDetails> restored = [];
  bool emitRestoreEvents = false;
  int buys = 0, completions = 0;
  @override
  Stream<List<PurchaseDetails>> get purchases => events.stream;
  @override
  Future<List<ProductDetails>> products() async => [
    ProductDetails(
      id: fullAccessProductId,
      title: 'Tam Erişim',
      description: '',
      price: '₺499,00',
      rawPrice: 499,
      currencyCode: 'TRY',
    ),
  ];
  @override
  Future<bool> buy(ProductDetails product) async {
    buys++;
    return true;
  }

  @override
  Future<List<PurchaseDetails>> restore() async {
    if (emitRestoreEvents) events.add(restored);
    return restored;
  }

  @override
  Future<void> complete(PurchaseDetails purchase) async {
    completions++;
  }
}

class FakeAppleVerifier implements AppleTransactionVerifier {
  bool ready = true;
  bool valid = true;
  int checks = 0;
  @override
  Future<void> ensureReady() async {
    if (!ready) throw StateError('verification disabled');
  }

  @override
  Future<VerifiedPurchase> verify(String signedTransaction) async {
    checks++;
    if (!valid || signedTransaction != signed) throw StateError('invalid');
    return const VerifiedPurchase(
      owner: appleStoreOwner,
      productId: fullAccessProductId,
      transactionId: transaction,
    );
  }
}

void main() {
  test(
    'HTTP verifier sends only signed transaction and fails closed',
    () async {
      final now = DateTime.now().toUtc();
      var posts = 0;
      final client = MockClient((request) async {
        expect(request.url.path, '/functions/v1/verify-apple-purchase');
        expect(request.headers.containsKey('authorization'), isFalse);
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'status': 'ready',
              'mode': 'sandbox',
              'bundleId': appleBundleId,
              'productId': fullAccessProductId,
            }),
            200,
          );
        }
        posts++;
        expect(jsonDecode(request.body), {
          'productId': fullAccessProductId,
          'signedTransaction': signed,
        });
        return http.Response(
          jsonEncode({
            'signedTransactionHash': sha256
                .convert(utf8.encode(signed))
                .toString(),
            'status': 'verified',
            'mode': 'sandbox',
            'bundleId': appleBundleId,
            'productId': fullAccessProductId,
            'transactionId': transaction,
            'verifiedAt': now.toIso8601String(),
            'expiresAt': now.add(const Duration(hours: 24)).toIso8601String(),
          }),
          200,
        );
      });
      final verifier = HttpAppleTransactionVerifier(
        const BackendConfiguration(
          url: 'https://aaaaaaaaaaaaaaaaaaaa.supabase.co',
          publishableKey: 'sb_publishable_test',
        ),
        client: client,
      );
      addTearDown(verifier.close);
      expect((await verifier.verify(signed)).transactionId, transaction);
      expect(posts, 1);
    },
  );

  test(
    'Apple response must bind signed transaction, store, and short lease',
    () {
      final now = DateTime.now().toUtc();
      final data = {
        'signedTransactionHash': sha256.convert(utf8.encode(signed)).toString(),
        'status': 'verified',
        'mode': 'sandbox',
        'bundleId': appleBundleId,
        'productId': fullAccessProductId,
        'transactionId': transaction,
        'verifiedAt': now.toIso8601String(),
        'expiresAt': now.add(const Duration(hours: 24)).toIso8601String(),
      };
      expect(parseAppleVerification(200, data, signed).owner, appleStoreOwner);
      expect(
        () =>
            parseAppleVerification(200, {...data, 'bundleId': 'other'}, signed),
        throwsStateError,
      );
      expect(
        () => parseAppleVerification(200, data, 'other'),
        throwsStateError,
      );
      expect(
        () => parseAppleVerification(200, {
          ...data,
          'mode': 'production',
        }, signed),
        throwsStateError,
      );
    },
  );

  test('checkout grants only verified Apple transaction', () async {
    final store = FakeAppleStore();
    final verifier = FakeAppleVerifier();
    final gateway = ApplePurchaseGateway(store: store, verifier: verifier);
    addTearDown(() async {
      await gateway.dispose();
      await store.events.close();
    });
    final offers = await gateway.offers();
    expect(offers.single.id, fullAccessProductId);
    final buying = gateway.buy(fullAccessProductId, appleStoreOwner);
    await Future<void>.delayed(Duration.zero);
    final purchase = receipt(PurchaseStatus.purchased)
      ..pendingCompletePurchase = true;
    store.events.add([purchase]);
    expect((await buying).purchase?.transactionId, transaction);
    expect(store.completions, 1);
    expect(store.buys, 1);
    verifier.valid = false;
    store.restored = [receipt(PurchaseStatus.restored)];
    await expectLater(gateway.restore(appleStoreOwner), throwsStateError);
  });

  test('failed or incomplete restore never grants access', () async {
    final store = FakeAppleStore()
      ..restored = [receipt(PurchaseStatus.restored)];
    final verifier = FakeAppleVerifier()..valid = false;
    final gateway = ApplePurchaseGateway(store: store, verifier: verifier);
    addTearDown(() async {
      await gateway.dispose();
      await store.events.close();
    });
    await gateway.offers();
    await expectLater(gateway.restore(appleStoreOwner), throwsStateError);
    expect(store.completions, 0);
    store.restored = [];
    expect(await gateway.restore(appleStoreOwner), isEmpty);
  });

  test('restore events are verified only once', () async {
    final store = FakeAppleStore()
      ..emitRestoreEvents = true
      ..restored = [receipt(PurchaseStatus.restored)];
    final verifier = FakeAppleVerifier();
    final gateway = ApplePurchaseGateway(store: store, verifier: verifier);
    addTearDown(() async {
      await gateway.dispose();
      await store.events.close();
    });
    await gateway.offers();
    expect(
      (await gateway.restore(appleStoreOwner)).single.transactionId,
      transaction,
    );
    await Future<void>.delayed(Duration.zero);
    expect(verifier.checks, 1);
  });
}
