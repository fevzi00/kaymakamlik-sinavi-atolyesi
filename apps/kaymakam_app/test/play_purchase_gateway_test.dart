import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kaymakam_app/core/backend_configuration.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/play_purchase_gateway.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';

const owner = googlePlayOwner;
const transaction = '22222222-2222-4222-8222-222222222222';
const readyResponse = {
  'status': 'ready',
  'mode': 'test',
  'acceptsRealPurchases': false,
  'packageName': playPackageName,
  'productId': fullAccessProductId,
};
const verified = CheckoutResult(
  CheckoutStatus.verified,
  VerifiedPurchase(
    owner: owner,
    productId: fullAccessProductId,
    transactionId: transaction,
  ),
);

PurchaseDetails receipt(
  PurchaseStatus status, {
  String id = fullAccessProductId,
  String token = 'token',
}) => PurchaseDetails(
  productID: id,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: token,
    source: 'google_play',
  ),
  transactionDate: null,
  status: status,
);

class FakeStore implements PlayStoreClient {
  final events = StreamController<List<PurchaseDetails>>.broadcast();
  int buys = 0, restores = 0, queries = 0;
  bool launched = true;
  List<PurchaseDetails> ownedItems = [];
  @override
  Stream<List<PurchaseDetails>> get purchases => events.stream;
  @override
  Future<List<ProductDetails>> products() async {
    queries++;
    return [
      ProductDetails(
        id: fullAccessProductId,
        title: 'Store title',
        description: 'Store description',
        price: '₺499,00',
        rawPrice: 499,
        currencyCode: 'TRY',
      ),
      ProductDetails(
        id: 'foreign',
        title: 'Foreign',
        description: 'Foreign',
        price: '₺1',
        rawPrice: 1,
        currencyCode: 'TRY',
      ),
    ];
  }

  @override
  Future<bool> buy(ProductDetails product) async {
    buys++;
    return launched;
  }

  @override
  Future<List<PurchaseDetails>> owned() async {
    restores++;
    return ownedItems;
  }
}

class FakeVerifier implements PlayReceiptVerifier {
  int calls = 0;
  bool fails = false;
  bool ready = true;
  CheckoutResult result = verified;
  Completer<CheckoutResult>? pending;
  @override
  Future<void> ensureReady() async {
    if (!ready) throw StateError('Backend configuration required');
  }

  @override
  Future<CheckoutResult> verify(String token, String user) async {
    calls++;
    if (fails) throw StateError('private error');
    return pending == null ? result : await pending!.future;
  }
}

void main() {
  late FakeStore store;
  late FakeVerifier verifier;
  late PlayPurchaseGateway gateway;
  String? storeContext;
  setUp(() {
    store = FakeStore();
    verifier = FakeVerifier();
    storeContext = owner;
    gateway = PlayPurchaseGateway(
      store: store,
      verifier: verifier,
      currentOwner: () => storeContext,
      enabled: true,
      checkoutTimeout: const Duration(milliseconds: 80),
    );
  });
  tearDown(() async {
    await gateway.dispose();
    await store.events.close();
  });

  test(
    'store context does not need an application account or local user ID',
    () {
      expect(currentStoreOwner(), googlePlayOwner);
      expect(gateway.configured, isTrue);
    },
  );
  test('default-disabled adapter cannot query, buy or restore', () async {
    final disabled = PlayPurchaseGateway(
      store: store,
      verifier: verifier,
      currentOwner: () => owner,
    );
    addTearDown(disabled.dispose);
    expect(await disabled.offers(), isEmpty);
    await expectLater(
      disabled.buy(fullAccessProductId, owner),
      throwsStateError,
    );
    await expectLater(disabled.restore(owner), throwsStateError);
    expect(store.buys + store.restores + store.queries, 0);
  });
  test(
    'missing backend configuration cannot open checkout or restore',
    () async {
      await gateway.offers();
      verifier.ready = false;
      await expectLater(
        gateway.buy(fullAccessProductId, owner),
        throwsStateError,
      );
      await expectLater(gateway.restore(owner), throwsStateError);
      expect(store.buys + store.restores, 0);
    },
  );
  test(
    'store price used, unknown products omitted and no app account required',
    () async {
      expect((await gateway.offers()).single.price, '₺499,00');
      final buying = gateway.buy(fullAccessProductId, owner);
      store.events.add([receipt(PurchaseStatus.purchased)]);
      expect((await buying).status, CheckoutStatus.verified);
      expect(store.buys, 1);
      expect(verifier.calls, 1);
    },
  );
  test(
    'pending does not verify and later completed stream updates controller',
    () async {
      final controller = PurchaseController(
        gateway: gateway,
        owner: owner,
        productIds: {fullAccessProductId},
      );
      addTearDown(controller.dispose);
      await controller.load();
      final buying = controller.buy(fullAccessProductId);
      store.events.add([receipt(PurchaseStatus.pending)]);
      await buying;
      expect(controller.phase, PurchasePhase.pending);
      expect(verifier.calls, 0);
      await expectLater(
        gateway.buy(fullAccessProductId, owner),
        throwsStateError,
      );
      store.events.add([receipt(PurchaseStatus.purchased)]);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(controller.phase, PurchasePhase.ready);
      expect(controller.message, 'Satın alma doğrulandı.');
      expect(store.buys, 1);
    },
  );
  test('cancel does not call backend; another attempt may be made', () async {
    await gateway.offers();
    final buying = gateway.buy(fullAccessProductId, owner);
    store.events.add([receipt(PurchaseStatus.canceled)]);
    expect((await buying).status, CheckoutStatus.canceled);
    expect(verifier.calls, 0);
    store.launched = false;
    expect(
      (await gateway.buy(fullAccessProductId, owner)).status,
      CheckoutStatus.canceled,
    );
  });
  test('unknown product and empty receipt never verify', () async {
    await gateway.offers();
    await expectLater(gateway.buy('unknown', owner), throwsStateError);
    final buying = gateway.buy(fullAccessProductId, owner);
    final expectation = expectLater(buying, throwsStateError);
    store.events.add([receipt(PurchaseStatus.purchased, token: '')]);
    await expectation;
    expect(verifier.calls, 0);
  });
  test(
    'timeout is pending, not success, and blocks duplicate purchase',
    () async {
      await gateway.offers();
      expect(
        (await gateway.buy(fullAccessProductId, owner)).status,
        CheckoutStatus.pending,
      );
      await expectLater(
        gateway.buy(fullAccessProductId, owner),
        throwsStateError,
      );
      expect(verifier.calls, 0);
      expect(store.buys, 1);
    },
  );
  test(
    'restore re-verifies owned receipts and filters foreign products',
    () async {
      store.ownedItems = [
        receipt(PurchaseStatus.restored),
        receipt(PurchaseStatus.restored, id: 'foreign'),
      ];
      expect((await gateway.restore(owner)).single.transactionId, transaction);
      expect(verifier.calls, 1);
      expect(store.restores, 1);
    },
  );
  test(
    'failed server verification never reports success; restore can retry',
    () async {
      await gateway.offers();
      verifier.fails = true;
      final expectation = expectLater(
        gateway.buy(fullAccessProductId, owner),
        throwsStateError,
      );
      store.events.add([receipt(PurchaseStatus.purchased)]);
      await expectation;
      verifier.fails = false;
      store.ownedItems = [receipt(PurchaseStatus.restored)];
      expect(await gateway.restore(owner), hasLength(1));
    },
  );
  test(
    'unavailable store context during verification discards success',
    () async {
      await gateway.offers();
      verifier.pending = Completer<CheckoutResult>();
      final expectation = expectLater(
        gateway.buy(fullAccessProductId, owner),
        throwsStateError,
      );
      store.events.add([receipt(PurchaseStatus.purchased)]);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      storeContext = null;
      verifier.pending!.complete(verified);
      await expectation;
    },
  );
  test('forged or incomplete backend response fails closed', () {
    final body = {
      'status': 'verified',
      'tokenHash': sha256.convert(utf8.encode('token')).toString(),
      'productId': fullAccessProductId,
      'packageName': playPackageName,
      'transactionId': transaction,
      'acknowledged': true,
      'isTest': true,
    };
    expect(
      parsePlayVerification(200, body, owner, token: 'token').status,
      CheckoutStatus.verified,
    );
    for (final change in [
      <String, dynamic>{'tokenHash': 'other'},
      {'acknowledged': false},
      {'productId': 'other'},
      {'packageName': 'other'},
      {'transactionId': ''},
      {'isTest': false},
    ]) {
      expect(
        () => parsePlayVerification(
          200,
          {...body, ...change},
          owner,
          token: 'token',
        ),
        throwsStateError,
      );
    }
    expect(
      () => parsePlayVerification(503, body, owner, token: 'token'),
      throwsStateError,
    );
    expect(
      parsePlayVerification(
        202,
        {'status': 'pending', 'tokenHash': body['tokenHash']},
        owner,
        token: 'token',
      ).status,
      CheckoutStatus.pending,
    );
  });
  test(
    'HTTP verifier sends only product and token, no Auth or user identity',
    () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          'https://hblatgplacvdaaokxiwr.supabase.co/functions/v1/verify-play-purchase',
        );
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(request.headers['apikey'], 'sb_publishable_test');
        if (request.method == 'GET') {
          expect(request.body, isEmpty);
          return http.Response(jsonEncode(readyResponse), 200);
        }
        expect(jsonDecode(request.body), {
          'productId': fullAccessProductId,
          'purchaseToken': 'owned-token',
        });
        return http.Response(
          jsonEncode({
            'status': 'verified',
            'tokenHash': sha256.convert(utf8.encode('owned-token')).toString(),
            'productId': fullAccessProductId,
            'packageName': playPackageName,
            'transactionId': transaction,
            'acknowledged': true,
            'isTest': true,
          }),
          200,
        );
      });
      final httpVerifier = HttpPlayReceiptVerifier(
        const BackendConfiguration(
          url: 'https://hblatgplacvdaaokxiwr.supabase.co',
          publishableKey: 'sb_publishable_test',
        ),
        client: client,
      );
      addTearDown(httpVerifier.close);
      expect(
        (await httpVerifier.verify('owned-token', owner)).status,
        CheckoutStatus.verified,
      );
    },
  );
  test('preflight rejects closed, incompatible and unreachable backend before checkout', () async {
    for (final variant in [
      'closed',
      'live',
      'wrongProduct',
      'wrongPackage',
      'malformed',
      'offline',
    ]) {
      var posts = 0;
      final httpVerifier = HttpPlayReceiptVerifier(
        const BackendConfiguration(
          url: 'https://hblatgplacvdaaokxiwr.supabase.co',
          publishableKey: 'sb_publishable_test',
        ),
        client: MockClient((request) async {
          if (request.method == 'POST') posts++;
          if (variant == 'offline') {
            throw http.ClientException('private transport details');
          }
          if (variant == 'closed') {
            return http.Response(
              '{"error":"purchase_verification_disabled"}',
              503,
            );
          }
          if (variant == 'malformed') {
            return http.Response('private HTML response', 502);
          }
          return http.Response(
            jsonEncode({
              ...readyResponse,
              if (variant == 'live') 'acceptsRealPurchases': true,
              if (variant == 'wrongProduct') 'productId': 'foreign',
              if (variant == 'wrongPackage') 'packageName': 'foreign',
            }),
            200,
          );
        }),
      );
      final guarded = PlayPurchaseGateway(
        store: store,
        verifier: httpVerifier,
        enabled: true,
      );
      await expectLater(
        guarded.offers(),
        throwsA(isA<PurchaseReadinessException>()),
      );
      await expectLater(
        guarded.buy(fullAccessProductId, owner),
        throwsA(isA<PurchaseReadinessException>()),
      );
      await expectLater(
        guarded.restore(owner),
        throwsA(isA<PurchaseReadinessException>()),
      );
      expect(posts + store.buys + store.queries + store.restores, 0);
      await guarded.dispose();
    }
  });
  test(
    'preflight is rechecked before buy even if products were loaded earlier',
    () async {
      var enabled = true;
      final httpVerifier = HttpPlayReceiptVerifier(
        const BackendConfiguration(
          url: 'https://hblatgplacvdaaokxiwr.supabase.co',
          publishableKey: 'sb_publishable_test',
        ),
        client: MockClient(
          (request) async => enabled
              ? http.Response(jsonEncode(readyResponse), 200)
              : http.Response(
                  '{"error":"purchase_verification_disabled"}',
                  503,
                ),
        ),
      );
      final guarded = PlayPurchaseGateway(
        store: store,
        verifier: httpVerifier,
        enabled: true,
      );
      addTearDown(guarded.dispose);
      expect(await guarded.offers(), hasLength(1));
      enabled = false;
      await expectLater(
        guarded.buy(fullAccessProductId, owner),
        throwsA(isA<PurchaseReadinessException>()),
      );
      expect(store.buys, 0);
    },
  );
  test(
    'new app runtime restores Play ownership and empty owned list clears it',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      store.ownedItems = [receipt(PurchaseStatus.restored)];
      final runtime = MembershipRuntime(gateway: gateway);
      addTearDown(runtime.dispose);
      await runtime.refresh();
      expect(runtime.hasVerifiedTestPurchase, isTrue);
      expect(runtime.purchases.verifiedPurchase!.transactionId, transaction);
      store.ownedItems = [];
      await runtime.refresh();
      expect(runtime.hasVerifiedTestPurchase, isFalse);
      expect(store.restores, 2);
    },
  );
}
