import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:kaymakam_app/core/backend_configuration.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/membership_screen.dart';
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
  bool ownedFails = false;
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
    if (ownedFails) throw StateError('store unavailable');
    return ownedItems;
  }
}

class FakeInAppPurchase implements InAppPurchase {
  final events = StreamController<List<PurchaseDetails>>.broadcast();
  final checkoutParams = <GooglePlayPurchaseParam>[];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => events.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async => ProductDetailsResponse(
    productDetails: [
      ProductDetails(
        id: fullAccessProductId,
        title: 'Tam Erişim',
        description: 'Tek seferlik satın alma',
        price: '₺499,00',
        rawPrice: 499,
        currencyCode: 'TRY',
      ),
    ],
    notFoundIDs: const [],
  );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    checkoutParams.add(purchaseParam as GooglePlayPurchaseParam);
    events.add([receipt(PurchaseStatus.canceled)]);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
  TestWidgetsFlutterBinding.ensureInitialized();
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
      checkoutReturnDelay: Duration.zero,
    );
  });
  tearDown(() async {
    await gateway.dispose();
    await store.events.close();
  });

  for (final expiresBeforeCheckout in [false, true]) {
    test(
      expiresBeforeCheckout
          ? 'expired discount refreshes the price without opening checkout'
          : 'discounted price launches checkout with its current offer token',
      () async {
        const channel = MethodChannel('$playPackageName/play_offers');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        var eligible = true;
        var token = 'initial-offer';
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'getOneTimeDiscount');
          expect(call.arguments, {'productId': fullAccessProductId});
          return eligible
              ? {
                  'offerToken': token,
                  'formattedPrice': '₺199,00',
                  'priceMicros': 199000000,
                  'currencyCode': 'TRY',
                  'startTimeMillis': DateTime.utc(
                    2026,
                    12,
                    9,
                    6,
                  ).millisecondsSinceEpoch,
                  'endTimeMillis': DateTime.utc(
                    2026,
                    12,
                    31,
                    21,
                  ).millisecondsSinceEpoch,
                }
              : null;
        });
        final platform = FakeInAppPurchase();
        final adapter = PlayPurchaseGateway(
          store: FlutterPlayStoreClient(platform),
          verifier: verifier,
          enabled: true,
          checkoutTimeout: const Duration(seconds: 1),
        );
        final controller = PurchaseController(
          gateway: adapter,
          owner: owner,
          productIds: {fullAccessProductId},
        );
        addTearDown(() async {
          controller.dispose();
          await adapter.dispose();
          await platform.events.close();
          messenger.setMockMethodCallHandler(channel, null);
        });

        await controller.load();
        expect(controller.offers.single.price, '₺199,00');
        expect(controller.offers.single.originalPrice, '₺499,00');
        expect(
          controller.offers.single.discountPeriod,
          '09.12.2026 – 31.12.2026',
        );

        eligible = !expiresBeforeCheckout;
        token = 'current-offer';
        await controller.buy(fullAccessProductId);
        if (expiresBeforeCheckout) {
          expect(platform.checkoutParams, isEmpty);
          expect(controller.offers.single.price, '₺499,00');
          expect(controller.offers.single.originalPrice, isNull);
          expect(controller.canBuy, isTrue);
          await controller.buy(fullAccessProductId);
          expect(platform.checkoutParams.single.offerToken, isNull);

          eligible = true;
          await controller.buy(fullAccessProductId);
          expect(platform.checkoutParams, hasLength(1));
          expect(controller.offers.single.price, '₺199,00');
        } else {
          expect(platform.checkoutParams.single.offerToken, 'current-offer');
          expect(
            platform.checkoutParams.single.productDetails.id,
            fullAccessProductId,
          );
        }
      },
    );
  }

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
  test(
    'return without a store event stops busy state and permits safe restore',
    () async {
      final controller = PurchaseController(
        gateway: gateway,
        owner: owner,
        productIds: {fullAccessProductId},
      );
      addTearDown(controller.dispose);
      await controller.load();
      final buying = controller.buy(fullAccessProductId);
      await Future<void>.delayed(const Duration(milliseconds: 1));
      await controller.resumeCheckout();
      await buying;
      expect(controller.busy, isFalse);
      expect(controller.phase, PurchasePhase.pending);
      expect(controller.verifiedPurchase, isNull);
      expect(controller.canBuy, isFalse);
      expect(controller.canRestore, isTrue);
      await controller.restore();
      expect(controller.phase, PurchasePhase.ready);
      expect(controller.canBuy, isTrue);
    },
  );

  test(
    'return reconciles an owned purchase only after server verification',
    () async {
      await gateway.offers();
      final buying = gateway.buy(fullAccessProductId, owner);
      await Future<void>.delayed(const Duration(milliseconds: 1));
      store.ownedItems = [receipt(PurchaseStatus.restored)];
      await gateway.resumeCheckout(owner);
      expect((await buying).status, CheckoutStatus.verified);
      expect(verifier.calls, 1);
    },
  );

  test(
    'failed store query on return is unconfirmed and never grants access',
    () async {
      await gateway.offers();
      final buying = gateway.buy(fullAccessProductId, owner);
      await Future<void>.delayed(const Duration(milliseconds: 1));
      store.ownedFails = true;
      await gateway.resumeCheckout(owner);
      final result = await buying;
      expect(result.awaitingStoreResponse, isTrue);
      expect(result.purchase, isNull);
      await expectLater(
        gateway.buy(fullAccessProductId, owner),
        throwsStateError,
      );
    },
  );

  test(
    'late verified event still delivers after an unconfirmed return',
    () async {
      final controller = PurchaseController(
        gateway: gateway,
        owner: owner,
        productIds: {fullAccessProductId},
      );
      addTearDown(controller.dispose);
      await controller.load();
      final buying = controller.buy(fullAccessProductId);
      await Future<void>.delayed(const Duration(milliseconds: 1));
      await controller.resumeCheckout();
      await buying;
      store.events.add([receipt(PurchaseStatus.purchased)]);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(controller.verifiedPurchase?.transactionId, transaction);
      expect(controller.phase, PurchasePhase.ready);
    },
  );

  test(
    'real pending store purchase stays pending after return and restore',
    () async {
      final controller = PurchaseController(
        gateway: gateway,
        owner: owner,
        productIds: {fullAccessProductId},
      );
      addTearDown(controller.dispose);
      await controller.load();
      final buying = controller.buy(fullAccessProductId);
      await Future<void>.delayed(const Duration(milliseconds: 1));
      store.ownedItems = [receipt(PurchaseStatus.pending)];
      await controller.resumeCheckout();
      await buying;
      await controller.restore();
      expect(controller.phase, PurchasePhase.pending);
      expect(controller.busy, isFalse);
      expect(controller.canBuy, isFalse);
      expect(controller.verifiedPurchase, isNull);
    },
  );

  testWidgets('membership spinner stops when Play returns without a callback', (
    tester,
  ) async {
    late MembershipRuntime runtime;
    await tester.runAsync(() async {
      await gateway.dispose();
      gateway = PlayPurchaseGateway(
        store: store,
        verifier: verifier,
        enabled: true,
        checkoutReturnDelay: Duration.zero,
      );
      runtime = MembershipRuntime(gateway: gateway);
      await runtime.purchases.load();
    });
    addTearDown(runtime.dispose);
    await tester.pumpWidget(
      MembershipScope(
        runtime: runtime,
        child: const MaterialApp(home: MembershipScreen()),
      ),
    );
    late Future<void> buying;
    await tester.runAsync(() async {
      buying = runtime.purchases.buy(fullAccessProductId);
      await Future<void>.delayed(const Duration(milliseconds: 1));
    });
    await tester.pump();
    expect(runtime.purchases.busy, isTrue);
    await tester.scrollUntilVisible(
      find.byType(CircularProgressIndicator),
      200,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.runAsync(() async {
      runtime.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await buying;
    });
    await tester.pump();
    expect(runtime.purchases.busy, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(runtime.hasVerifiedTestPurchase, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(seconds: 20)));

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
