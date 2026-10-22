import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/membership_screen.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';

class FakeGateway implements PurchaseGateway {
  @override
  bool configured = true;
  int buys = 0, restores = 0;
  CheckoutResult result = const CheckoutResult(CheckoutStatus.canceled);
  Completer<CheckoutResult>? checkout;
  bool failRestore = false;
  Object? catalogError;
  bool emptyCatalog = false;
  List<VerifiedPurchase> restored = [];
  @override
  Future<List<StoreOffer>> offers() async {
    if (catalogError != null) throw catalogError!;
    return emptyCatalog
        ? const []
        : const [
            StoreOffer('premium', 'Test plan', 'Test price', 'Test terms'),
            StoreOffer('unknown', 'Unknown', 'Test price', 'Test terms'),
          ];
  }

  @override
  Future<CheckoutResult> buy(String id, String owner) async {
    buys++;
    return checkout == null ? result : await checkout!.future;
  }

  @override
  Future<List<VerifiedPurchase>> restore(String owner) async {
    restores++;
    if (failRestore) throw StateError('offline');
    return restored;
  }
}

void main() {
  test('catalog error or empty catalog survives successful empty restoration and retry', () async {
    for (final failed in [false, true]) {
      final gateway = FakeGateway()..emptyCatalog = true;
      if (failed) gateway.catalogError = StateError('private store detail');
      final c = PurchaseController(
        gateway: gateway,
        owner: 'owner',
        productIds: {'premium'},
      );
      await c.load();
      final original = c.catalogMessage;
      expect(original, isNotNull);
      await c.restore();
      expect(c.catalogMessage, original);
      expect(c.message, contains('etkin satın alma bulunamadı'));
      expect(c.canBuy, isFalse);
      gateway.emptyCatalog = false;
      gateway.catalogError = null;
      await c.load();
      expect(c.catalogMessage, isNull);
      expect(c.canBuy, isTrue);
      c.dispose();
    }
  });
  testWidgets(
    'empty restore does not hide the missing product notice or reload button',
    (tester) async {
      final gateway = FakeGateway()..emptyCatalog = true;
      final runtime = MembershipRuntime(gateway: gateway);
      addTearDown(runtime.dispose);
      await runtime.refresh();
      await tester.pumpWidget(
        MembershipScope(
          runtime: runtime,
          child: const MaterialApp(home: MembershipScreen()),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Satın alma paketi yüklenemedi'),
        160,
      );
      expect(find.text('Satın alma paketi yüklenemedi'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Paketleri yeniden yükle'),
        200,
      );
      final retry = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Paketleri yeniden yükle'),
      );
      expect(retry.onPressed, isNotNull);
      expect(find.text('Test satın alımını başlat'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('license test confirmation can be cancelled without checkout', (
    tester,
  ) async {
    bool? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                confirmed = await showLicenseTestConfirmation(context);
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Yalnız Google Play lisans testi'), findsOneWidget);
    expect(
      find.textContaining('ücretsiz ödeme garantisi vermez'),
      findsOneWidget,
    );
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);
  });
  final now = DateTime.utc(2026, 10, 14);
  VerifiedPurchase purchase({
    String owner = 'owner',
    bool revoked = false,
    DateTime? expires,
  }) => VerifiedPurchase(
    owner: owner,
    productId: 'premium',
    transactionId: 'transaction',
    revoked: revoked,
    expiresAt: expires,
  );
  PurchaseController controller(FakeGateway gateway) => PurchaseController(
    gateway: gateway,
    owner: 'owner',
    productIds: {'premium'},
    clock: () => now,
  );

  test('unconfigured store cannot buy or restore', () async {
    final gateway = FakeGateway()..configured = false;
    final c = controller(gateway);
    addTearDown(c.dispose);
    await c.load();
    await c.buy('premium');
    await c.restore();
    expect(c.phase, PurchasePhase.unavailable);
    expect(gateway.buys + gateway.restores, 0);
  });

  test(
    'filters products and prevents simultaneous purchase and restore',
    () async {
      final gateway = FakeGateway()..checkout = Completer<CheckoutResult>();
      final c = controller(gateway);
      addTearDown(c.dispose);
      await c.load();
      expect(c.offers.map((o) => o.id), ['premium']);
      await c.buy('unknown');
      final first = c.buy('premium');
      await c.buy('premium');
      await c.restore();
      expect(gateway.buys, 1);
      expect(gateway.restores, 0);
      gateway.checkout!.complete(const CheckoutResult(CheckoutStatus.canceled));
      await first;
      expect(c.phase, PurchasePhase.ready);
    },
  );

  test(
    'pending checkout stays pending across failed or empty restoration',
    () async {
      final gateway = FakeGateway()
        ..result = const CheckoutResult(CheckoutStatus.pending);
      final c = controller(gateway);
      addTearDown(c.dispose);
      await c.load();
      await c.buy('premium');
      await c.load();
      await c.buy('premium');
      expect(gateway.buys, 1);
      await c.restore();
      expect(c.phase, PurchasePhase.pending);
      gateway.failRestore = true;
      await c.restore();
      expect(c.phase, PurchasePhase.pending);
      gateway.failRestore = false;
      gateway.restored = [purchase(expires: now.add(const Duration(days: 1)))];
      await c.restore();
      expect(c.phase, PurchasePhase.ready);
      expect(c.message, 'Satın alımların doğrulandı.');
    },
  );

  test('mismatched expired and revoked receipts never report successful verification', () async {
    for (final invalid in [
      purchase(owner: 'other'),
      purchase(revoked: true),
      purchase(expires: now),
      purchase(expires: now.subtract(const Duration(days: 1))),
    ]) {
      final gateway = FakeGateway()
        ..result = CheckoutResult(CheckoutStatus.verified, invalid);
      final c = controller(gateway);
      await c.load();
      await c.buy('premium');
      expect(c.phase, PurchasePhase.error);
      gateway.restored = [invalid];
      await c.restore();
      expect(c.message, contains('etkin satın alma bulunamadı'));
      c.dispose();
    }
  });

  test('valid verified purchase reports success and completion after dispose is safe', () async {
    final gateway = FakeGateway()
      ..result = CheckoutResult(CheckoutStatus.verified, purchase());
    final c = controller(gateway);
    await c.load();
    await c.buy('premium');
    expect(c.message, 'Satın alma doğrulandı.');
    gateway.checkout = Completer<CheckoutResult>();
    final pending = c.buy('premium');
    c.dispose();
    gateway.checkout!.complete(const CheckoutResult(CheckoutStatus.canceled));
    await pending;
  });

  testWidgets(
    'membership screen is readable on a small screen and cannot charge',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: MembershipScreen()));
      await tester.scrollUntilVisible(
        find.text('Tam Erişim henüz satışta değil'),
        200,
      );
      expect(find.text('Tam Erişim henüz satışta değil'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Satın al'), findsNothing);
      await tester.scrollUntilVisible(
        find.textContaining('Uygulama hesabı gerekmez'),
        200,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Uygulama hesabı gerekmez'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Satın alımları geri yükle'),
        200,
      );
      final restore = tester.widget<OutlinedButton>(
        find.byWidgetPredicate((w) => w is OutlinedButton),
      );
      expect(restore.onPressed, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
