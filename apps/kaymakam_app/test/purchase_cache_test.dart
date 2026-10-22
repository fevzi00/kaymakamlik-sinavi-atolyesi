import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/features/membership/purchase_cache.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/play_purchase_gateway.dart';

class MemoryLease implements PurchaseCache {
  VerifiedPurchase? value;
  @override
  Future<VerifiedPurchase?> read() async => value;
  @override
  Future<void> write(VerifiedPurchase? purchase) async {
    value = purchase;
  }
}

class OfflineStore implements PurchaseGateway {
  bool offline = true, revoked = false;
  @override
  bool get configured => true;
  @override
  Future<List<StoreOffer>> offers() async => [];
  @override
  Future<CheckoutResult> buy(String id, String owner) async =>
      const CheckoutResult(CheckoutStatus.canceled);
  @override
  Future<List<VerifiedPurchase>> restore(String owner) async {
    if (revoked) throw const PurchaseRevokedException();
    if (offline) throw StateError('offline');
    return [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('cold restart retains bounded lease offline; empty restore and definitive denial clear it', () async {
    var now = DateTime.now();
    final cache = MemoryLease();
    final saved = VerifiedPurchase(
      owner: googlePlayOwner,
      productId: fullAccessProductId,
      transactionId: 'verified',
      verifiedAt: now.subtract(const Duration(hours: 2)),
      expiresAt: now.add(const Duration(hours: 22)),
    );
    for (final revoked in [false, true]) {
      cache.value = saved;
      final store = OfflineStore();
      final runtime = MembershipRuntime(
        gateway: store,
        cache: cache,
        demoLimitsEnabled: true,
        clock: () => now,
      );
      await runtime.refresh();
      expect(runtime.hasFullStudyAccess, true);
      expect(runtime.purchases.verifiedPurchase!.expiresAt, saved.expiresAt);
      store.offline = false;
      store.revoked = revoked;
      await runtime.refresh();
      await Future<void>.delayed(Duration.zero);
      expect(runtime.hasFullStudyAccess, false);
      expect(cache.value, isNull);
      runtime.dispose();
    }
    cache.value = saved;
    now = now.add(const Duration(hours: 23));
    final expired = MembershipRuntime(
      gateway: OfflineStore(),
      cache: cache,
      demoLimitsEnabled: true,
      clock: () => now,
    );
    await expired.refresh();
    expect(expired.hasFullStudyAccess, false);
    expired.dispose();
  });
  test('native lease contains no token and monotonic remainder cannot extend expiry', () async {
    final now = DateTime.now();
    final receipt = {
      'owner': googlePlayOwner,
      'productId': fullAccessProductId,
      'transactionId': 'verified',
      'verifiedAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
      'expiresAt': now.add(const Duration(hours: 23)).toIso8601String(),
    };
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AndroidPurchaseCache.channel, (call) async {
          calls.add(call);
          return call.method == 'read'
              ? {'value': jsonEncode(receipt), 'remainingMillis': 3600000}
              : null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidPurchaseCache.channel, null),
    );
    const cache = AndroidPurchaseCache();
    final result = await cache.read();
    expect(
      result!.expiresAt!.difference(DateTime.now()).inMinutes,
      lessThanOrEqualTo(60),
    );
    await cache.write(result);
    expect(
      (calls.last.arguments as Map)['value'],
      isNot(contains('purchaseToken')),
    );
    await cache.write(null);
    expect(calls.last.method, 'clear');
  });
  test('live parser requires time bounded server proof; definitive denial is distinct from outage', () {
    // Reuse the hash of the literal test token; no real purchase data.
    const hash =
        '3c469e9d6c5875d37a43f353d4f88e61fcf812c66eee3457465a40b0da4153e0';
    final now = DateTime.now().toUtc();
    final data = {
      'status': 'verified',
      'productId': fullAccessProductId,
      'packageName': playPackageName,
      'tokenHash': hash,
      'transactionId': '22222222-2222-4222-8222-222222222222',
      'acknowledged': true,
      'isTest': false,
      'verifiedAt': now.toIso8601String(),
      'expiresAt': now.add(const Duration(hours: 24)).toIso8601String(),
    };
    expect(
      parsePlayVerification(
        200,
        data,
        googlePlayOwner,
        token: 'token',
        allowReal: true,
      ).status,
      CheckoutStatus.verified,
    );
    expect(
      () => parsePlayVerification(200, data, googlePlayOwner, token: 'token'),
      throwsStateError,
    );
    expect(
      () => parsePlayVerification(
        409,
        {'tokenHash': hash, 'error': 'purchase_not_eligible'},
        googlePlayOwner,
        token: 'token',
      ),
      throwsA(isA<PurchaseRevokedException>()),
    );
    expect(
      () => parsePlayVerification(
        200,
        {
          ...data,
          'expiresAt': now.add(const Duration(days: 2)).toIso8601String(),
        },
        googlePlayOwner,
        token: 'token',
        allowReal: true,
      ),
      throwsStateError,
    );
  });
}
