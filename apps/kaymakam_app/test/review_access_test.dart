import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kaymakam_app/features/membership/review_access.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/membership_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const fixtureCode = 'local-fixture-not-a-real-review-key';
  final hash = sha256.convert(utf8.encode(fixtureCode)).toString();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('unconfigured/invalid hash cannot enable access', () async {
    for (final value in ['', 'invalid', 'A' * 64]) {
      final access = ReviewAccess(codeHash: value);
      expect(await access.activate(fixtureCode), false);
      expect(access.active, false);
    }
  });
  test('only matching code enables access; only hash persists', () async {
    final access = ReviewAccess(codeHash: hash);
    expect(await access.activate('wrong'), false);
    expect(await access.activate(' $fixtureCode '), true);
    expect(access.active, true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ReviewAccess.storageKey), hash);
    expect(prefs.getKeys(), {ReviewAccess.storageKey});
    final restored = ReviewAccess(codeHash: hash);
    await restored.load();
    expect(restored.active, true);
    expect(await restored.activate('wrong'), false);
    expect(restored.active, true);
    final rotated = ReviewAccess(codeHash: '0' * 64);
    await rotated.load();
    expect(rotated.active, false);
    await restored.deactivate();
    expect(restored.active, false);
    expect(prefs.containsKey(ReviewAccess.storageKey), false);
  });
  test(
    'review access works without store login and never creates purchase',
    () async {
      final runtime = MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: true,
        reviewAccess: ReviewAccess(codeHash: hash),
      );
      addTearDown(runtime.dispose);
      await runtime.refresh();
      expect(runtime.hasFullStudyAccess, false);
      expect(await runtime.activateReviewAccess(fixtureCode), true);
      expect(runtime.hasFullStudyAccess, true);
      expect(runtime.hasVerifiedTestPurchase, false);
      expect(runtime.purchases.verifiedPurchase, null);
      await runtime.deactivateReviewAccess();
      expect(runtime.hasFullStudyAccess, false);
    },
  );
  testWidgets(
    'review code dialog rejects wrong code and opens content without billing',
    (tester) async {
      final runtime = MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: true,
        reviewAccess: ReviewAccess(codeHash: hash),
      );
      addTearDown(runtime.dispose);
      await tester.pumpWidget(
        MembershipScope(
          runtime: runtime,
          child: const MaterialApp(home: MembershipScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('İnceleme erişimi'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('İnceleme erişimi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İnceleme erişimi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'wrong');
      await tester.tap(find.text('Erişimi aç'));
      await tester.pumpAndSettle();
      expect(find.text('Kod geçerli değil.'), findsOneWidget);
      expect(runtime.hasFullStudyAccess, false);
      await tester.enterText(find.byType(TextField), fixtureCode);
      await tester.tap(find.text('Erişimi aç'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(runtime.hasFullStudyAccess, true);
      expect(runtime.purchases.verifiedPurchase, null);
      expect(tester.takeException(), isNull);
    },
  );
}
