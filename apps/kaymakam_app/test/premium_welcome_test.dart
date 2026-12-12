import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/membership_screen.dart';
import 'package:kaymakam_app/features/membership/play_purchase_gateway.dart';
import 'package:kaymakam_app/features/membership/premium_welcome.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/review_access.dart';

class WelcomeStore implements PurchaseGateway {
  @override
  bool get configured => true;
  int buys = 0;
  int restores = 0;
  String price = '499,00 TL';
  String? originalPrice;
  Completer<List<VerifiedPurchase>>? restoration;
  List<VerifiedPurchase> owned = [];
  bool failRestore = false;

  @override
  Future<List<StoreOffer>> offers() async => [
    StoreOffer(
      fullAccessProductId,
      'Tam Erişim',
      price,
      'Tek seferlik ödeme · Abonelik değildir.',
      originalPrice: originalPrice,
    ),
  ];

  @override
  Future<List<VerifiedPurchase>> restore(String owner) async {
    restores++;
    if (failRestore) throw StateError('Store unavailable');
    return restoration == null ? owned : await restoration!.future;
  }

  @override
  Future<CheckoutResult> buy(String id, String owner) async {
    buys++;
    return const CheckoutResult(CheckoutStatus.canceled);
  }
}

class UpdatingWelcomeStore extends WelcomeStore
    implements PurchaseUpdateSource {
  final events = StreamController<CheckoutResult>.broadcast();
  @override
  Stream<CheckoutResult> get purchaseUpdates => events.stream;
}

Widget app(MembershipRuntime runtime, {Key? key, Widget? child}) =>
    MembershipScope(
      runtime: runtime,
      child: MaterialApp(
        key: key,
        home: PremiumWelcome(
          child: child ?? const Scaffold(body: Text('Çalışma alanı')),
        ),
      ),
    );

Future<void> pumpApp(
  WidgetTester tester,
  MembershipRuntime runtime, {
  Key? key,
  Widget? child,
}) async {
  addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
  await tester.pumpWidget(app(runtime, key: key, child: child));
  await tester.pumpAndSettle();
}

Future<void> waitForOffer(WidgetTester tester) async {
  await tester.pump(premiumWelcomeDelay);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'active campaign appears on launch once independently of welcome',
    (tester) async {
      SharedPreferences.setMockInitialValues({premiumWelcomeSeenKey: true});
      final gateway = WelcomeStore()
        ..price = '199,00 TL'
        ..originalPrice = '499,00 TL';
      final runtime = MembershipRuntime(
        gateway: gateway,
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);

      await pumpApp(tester, runtime);
      expect(find.text('Yıl sonu indirimi'), findsOneWidget);
      expect(find.text('199,00 TL'), findsOneWidget);
      expect(find.text('499,00 TL'), findsOneWidget);
      expect(find.text('İndirimi gör'), findsOneWidget);
      await tester.tap(find.byTooltip('Teklifi kapat'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        app(runtime, key: const ValueKey('campaign-reopen')),
      );
      await tester.pumpAndSettle();
      await waitForOffer(tester);
      expect(find.byType(PremiumWelcomeDialog), findsNothing);
      expect(gateway.buys, 0);
    },
  );

  testWidgets(
    'failed initial ownership check defers the offer without marking it seen',
    (tester) async {
      final gateway = WelcomeStore()..failRestore = true;
      final runtime = MembershipRuntime(
        gateway: gateway,
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      await pumpApp(tester, runtime);
      await waitForOffer(tester);
      expect(find.byType(PremiumWelcomeDialog), findsNothing);
      expect(
        (await SharedPreferences.getInstance()).containsKey(
          premiumWelcomeSeenKey,
        ),
        false,
      );
      gateway.failRestore = false;
      await tester.pumpWidget(
        app(runtime, key: const ValueKey('retry-launch')),
      );
      await tester.pumpAndSettle();
      await waitForOffer(tester);
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
    },
  );

  testWidgets('late verified or pending purchase closes only the offer route', (
    tester,
  ) async {
    for (final status in [CheckoutStatus.verified, CheckoutStatus.pending]) {
      SharedPreferences.setMockInitialValues({});
      final gateway = UpdatingWelcomeStore();
      final runtime = MembershipRuntime(
        gateway: gateway,
        demoLimitsEnabled: true,
      );
      await pumpApp(tester, runtime, key: ValueKey(status));
      await waitForOffer(tester);
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      // Another modal must survive a late store ownership update.
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(PremiumWelcomeDialog)),
          builder: (_) => const AlertDialog(title: Text('Diğer pencere')),
        ),
      );
      await tester.pumpAndSettle();
      gateway.events.add(
        CheckoutResult(
          status,
          status == CheckoutStatus.verified
              ? VerifiedPurchase(
                  owner: googlePlayOwner,
                  productId: fullAccessProductId,
                  transactionId: 'late-fixture',
                  verifiedAt: DateTime.now(),
                )
              : null,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(PremiumWelcomeDialog, skipOffstage: false),
        findsNothing,
      );
      expect(find.text('Diğer pencere'), findsOneWidget);
      expect(runtime.hasFullStudyAccess, status == CheckoutStatus.verified);
      expect(gateway.buys, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      runtime.dispose();
      await gateway.events.close();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('waits for restoration, closes freely and appears only once', (
    tester,
  ) async {
    final gateway = WelcomeStore()
      ..restoration = Completer<List<VerifiedPurchase>>();
    final runtime = MembershipRuntime(
      gateway: gateway,
      demoLimitsEnabled: true,
    );
    addTearDown(runtime.dispose);
    await pumpApp(tester, runtime);
    expect(gateway.restores, 1);
    await waitForOffer(tester);
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
    gateway.restoration!.complete([]);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(premiumWelcomeSeenKey), true);
    await tester.tap(find.byTooltip('Teklifi kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Çalışma alanı'), findsOneWidget);
    expect(gateway.buys, 0);
    await tester.pumpWidget(app(runtime, key: const ValueKey('second-launch')));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
  });

  testWidgets('restored purchaser never sees the offer', (tester) async {
    final gateway = WelcomeStore()
      ..restoration = Completer<List<VerifiedPurchase>>();
    final runtime = MembershipRuntime(
      gateway: gateway,
      demoLimitsEnabled: true,
    );
    await pumpApp(tester, runtime);
    gateway.restoration!.complete([
      VerifiedPurchase(
        owner: googlePlayOwner,
        productId: fullAccessProductId,
        transactionId: 'fixture-purchase',
        verifiedAt: DateTime.now(),
      ),
    ]);
    await tester.pumpAndSettle();
    await waitForOffer(tester);
    expect(runtime.hasFullStudyAccess, true);
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
    expect(
      await showPremiumOffer(tester.element(find.text('Çalışma alanı'))),
      false,
    );
    expect(
      (await SharedPreferences.getInstance()).containsKey(
        premiumWelcomeSeenKey,
      ),
      false,
    );
    expect(gateway.buys, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    runtime.dispose();
  });

  testWidgets('review access and unrestricted builds do not show an offer', (
    tester,
  ) async {
    final hash = 'a' * 64;
    SharedPreferences.setMockInitialValues({ReviewAccess.storageKey: hash});
    for (final demo in [true, false]) {
      final runtime = MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: demo,
        reviewAccess: ReviewAccess(codeHash: demo ? hash : ''),
      );
      await pumpApp(tester, runtime, key: ValueKey(demo));
      await waitForOffer(tester);
      expect(find.byType(PremiumWelcomeDialog), findsNothing);
      expect(
        await showPremiumOffer(tester.element(find.text('Çalışma alanı'))),
        false,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      runtime.dispose();
    }
  });

  testWidgets('offer opens purchase page, uses real store price, never buys', (
    tester,
  ) async {
    final gateway = WelcomeStore()..price = '₺549,00';
    final runtime = MembershipRuntime(
      gateway: gateway,
      demoLimitsEnabled: true,
    );
    addTearDown(runtime.dispose);
    await pumpApp(tester, runtime);
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
    await waitForOffer(tester);
    expect(find.text('₺549,00'), findsOneWidget);
    expect(find.text('499,00 TL'), findsNothing);
    await tester.ensureVisible(find.text('Tam Erişime geç'));
    await tester.tap(find.text('Tam Erişime geç'));
    await tester.pumpAndSettle();
    expect(find.byType(MembershipScreen), findsOneWidget);
    expect(find.text('₺549,00'), findsOneWidget);
    expect(gateway.buys, 0);
    expect(runtime.hasFullStudyAccess, false);
  });

  testWidgets('unavailable store allows dismissal and never invents checkout', (
    tester,
  ) async {
    final runtime = MembershipRuntime(
      gateway: const UnavailablePurchaseGateway(),
      demoLimitsEnabled: true,
    );
    addTearDown(runtime.dispose);
    await pumpApp(tester, runtime);
    await waitForOffer(tester);
    expect(find.text('499,00 TL'), findsNothing);
    expect(find.text('Güncel fiyat mağazadan alınır.'), findsOneWidget);
    await tester.ensureVisible(find.text('Ücretsiz devam et'));
    await tester.tap(find.text('Ücretsiz devam et'));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
    expect(runtime.hasFullStudyAccess, false);
  });

  testWidgets('automatic offer waits for 90 seconds of foreground use', (
    tester,
  ) async {
    final runtime = MembershipRuntime(
      gateway: WelcomeStore(),
      demoLimitsEnabled: true,
    );
    addTearDown(runtime.dispose);
    await pumpApp(tester, runtime);
    await tester.pump(const Duration(seconds: 40));
    expect(find.byType(PremiumWelcomeDialog), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 5));
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 49));
    expect(find.byType(PremiumWelcomeDialog), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
  });

  for (final modal in [false, true]) {
    testWidgets(
      'automatic offer waits until the ${modal ? 'modal' : 'study route'} closes',
      (tester) async {
        final runtime = MembershipRuntime(
          gateway: WelcomeStore(),
          demoLimitsEnabled: true,
        );
        addTearDown(runtime.dispose);
        await pumpApp(
          tester,
          runtime,
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  if (modal) {
                    unawaited(
                      showDialog<void>(
                        context: context,
                        builder: (_) =>
                            const AlertDialog(title: Text('Çalışma')),
                      ),
                    );
                  } else {
                    unawaited(
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => const Scaffold(body: Text('Çalışma')),
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Çalışmaya git'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Çalışmaya git'));
        await tester.pumpAndSettle();
        await waitForOffer(tester);
        expect(find.byType(PremiumWelcomeDialog), findsNothing);
        expect(
          (await SharedPreferences.getInstance()).containsKey(
            premiumWelcomeSeenKey,
          ),
          false,
        );
        Navigator.of(tester.element(find.text('Çalışma'))).pop();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      },
    );
  }

  testWidgets(
    'manual offer ignores seen preference and prevents duplicate modals',
    (tester) async {
      SharedPreferences.setMockInitialValues({premiumWelcomeSeenKey: true});
      final gateway = WelcomeStore();
      final runtime = MembershipRuntime(
        gateway: gateway,
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      await pumpApp(tester, runtime);
      final context = tester.element(find.text('Çalışma alanı'));
      final first = showPremiumOffer(context);
      expect(await showPremiumOffer(context), false);
      await tester.pumpAndSettle();
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      expect(runtime.hasFullStudyAccess, false);
      expect(gateway.buys, 0);
      await tester.tap(find.byTooltip('Teklifi kapat'));
      await tester.pumpAndSettle();
      expect(await first, true);

      final second = showPremiumOffer(context);
      await tester.pumpAndSettle();
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      await tester.tap(find.byTooltip('Teklifi kapat'));
      await tester.pumpAndSettle();
      expect(await second, true);
    },
  );

  testWidgets(
    'manual offer still opens restore and retry after a store failure',
    (tester) async {
      final gateway = WelcomeStore()..failRestore = true;
      final runtime = MembershipRuntime(
        gateway: gateway,
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      await pumpApp(tester, runtime);
      expect(runtime.purchases.phase, PurchasePhase.error);
      unawaited(showPremiumOffer(tester.element(find.text('Çalışma alanı'))));
      await tester.pumpAndSettle();
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      await tester.ensureVisible(find.text('Tam Erişime geç'));
      await tester.tap(find.text('Tam Erişime geç'));
      await tester.pumpAndSettle();
      expect(find.byType(MembershipScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Satın alımları geri yükle'),
        200,
      );
      expect(find.text('Satın alımları geri yükle'), findsOneWidget);
      expect(runtime.hasFullStudyAccess, false);
      expect(gateway.buys, 0);
    },
  );

  testWidgets('expired cached ownership does not block the manual offer', (
    tester,
  ) async {
    var now = DateTime.now();
    final gateway = WelcomeStore()
      ..owned = [
        VerifiedPurchase(
          owner: googlePlayOwner,
          productId: fullAccessProductId,
          transactionId: 'expired-fixture',
          verifiedAt: now,
          expiresAt: now.add(const Duration(hours: 1)),
        ),
      ];
    final runtime = MembershipRuntime(
      gateway: gateway,
      demoLimitsEnabled: true,
      clock: () => now,
    );
    await pumpApp(tester, runtime);
    expect(runtime.hasFullStudyAccess, true);
    now = now.add(const Duration(hours: 2));
    gateway.failRestore = true;
    unawaited(showPremiumOffer(tester.element(find.text('Çalışma alanı'))));
    await tester.pumpAndSettle();
    expect(runtime.purchases.verifiedPurchase, isNotNull);
    expect(runtime.hasFullStudyAccess, false);
    expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
    expect(gateway.buys, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    runtime.dispose();
  });
}
