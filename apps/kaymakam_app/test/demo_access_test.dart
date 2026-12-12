import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/core/bundled_content.dart';
import 'package:kaymakam_app/core/demo_catalog.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/play_purchase_gateway.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/study_access.dart';
import 'package:kaymakam_app/features/membership/premium_welcome.dart';
import 'package:kaymakam_app/features/mock/mock_exam_screen.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';
import 'package:kaymakam_app/features/subject/subject_list_screen.dart';
import 'package:kaymakam_app/features/workshop/workshop_screen.dart';
import 'package:kaymakam_app/core/study_data_builder.dart';

class StoreFixture implements PurchaseGateway {
  bool active = false, offline = false;
  @override
  bool get configured => true;
  @override
  Future<List<StoreOffer>> offers() async => [];
  @override
  Future<CheckoutResult> buy(String id, String owner) async =>
      const CheckoutResult(CheckoutStatus.canceled);
  @override
  Future<List<VerifiedPurchase>> restore(String owner) async {
    if (offline) throw StateError('offline');
    return active
        ? [
            VerifiedPurchase(
              owner: owner,
              productId: fullAccessProductId,
              transactionId: 'fixture-transaction',
            ),
          ]
        : [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('lock badge opens the space offer on every deliberate tap', (
    tester,
  ) async {
    final runtime = MembershipRuntime(
      gateway: const UnavailablePurchaseGateway(),
      demoLimitsEnabled: true,
    );
    addTearDown(runtime.dispose);
    await tester.pumpWidget(
      MembershipScope(
        runtime: runtime,
        child: const MaterialApp(
          home: Scaffold(body: Center(child: PremiumBadge())),
        ),
      ),
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byIcon(Icons.lock_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      expect(runtime.hasFullStudyAccess, false);
      await tester.tap(find.byTooltip('Teklifi kapat'));
      await tester.pumpAndSettle();
      expect(find.byType(PremiumWelcomeDialog), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });
  test('preview quota has a ten-question floor and never exceeds the pool', () {
    for (final entry in {
      0: 0,
      3: 3,
      9: 9,
      10: 10,
      19: 10,
      199: 10,
      200: 10,
      240: 12,
    }.entries) {
      expect(demoQuestionLimit(entry.key), entry.value);
    }
    expect(isFreeWorkshop('Ekonomi'), isFalse);
    expect(isFreeWorkshop('Ekonomi', daily: true), isTrue);
  });
  test('selection prefers documented entries and spans topics, stable across shuffles', () {
    // Metadata only: no generated question content.
    final entries = [
      for (var i = 0; i < 60; i++)
        DemoEntry(
          'id-${i.toString().padLeft(3, '0')}',
          'Anayasa Hukuku',
          'quiz',
          topic: 'topic-${i % 3}',
          quality: i < 30 ? 10 : 1,
        ),
    ];
    final selected = selectDemoIds(entries);
    expect(selected.length, 10);
    expect(selected, entries.take(10).map((e) => e.id).toSet());
    for (var seed = 0; seed < 5; seed++) {
      final shuffled = [...entries]..shuffle(Random(seed));
      expect(selectDemoIds(shuffled), selected);
    }
    expect(
      selectDemoIds([
        const DemoEntry('a', '', 'quiz'),
        const DemoEntry('b', 'S', 'unsupported'),
      ]),
      isEmpty,
    );
  });
  test('only two published subjects expose five percent with at least ten per mode', () async {
    final db = ExamDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final raw = File(BundledContent.assetPath).readAsStringSync();
    final pack = MobileContentPackage.parse(raw);
    await MobileContentPackageStore(db)
        .install(pack, expectedInstalledVersion: 0);
    final valid = (await SessionBuilder(db).buildSession(
      type: SessionType.mockQuiz,
      limit: 2147483647,
    )).map((t) => t.id).toSet();
    final entries = [
      for (final item in pack.items)
        if (valid.contains(item.id))
          DemoEntry.fromPayload(
            item.id,
            jsonDecode(item.payloadJson) as Map<String, dynamic>,
          ),
    ];
    final selected = selectDemoIds(entries);
    final totals = <String, int>{};
    for (final entry in entries) {
      final key = '${entry.subject}/${entry.mode}';
      totals[key] = (totals[key] ?? 0) + 1;
    }
    final groups = <String, int>{};
    for (final entry in entries.where((e) => selected.contains(e.id))) {
      expect(demoSubjects, contains(entry.subject));
      final key = '${entry.subject}/${entry.mode}';
      groups[key] = (groups[key] ?? 0) + 1;
    }
    expect(groups.length, 12);
    for (final group in groups.entries) {
      expect(
        group.value,
        demoQuestionLimit(totals[group.key]!),
        reason: group.key,
      );
    }
    expect(selected.length, 120);
    final counts = await SessionBuilder(db).countBySubject(
      type: SessionType.mockQuiz,
      userId: 'demo',
      allowedIds: selected,
    );
    expect(counts.length, 2);
    expect(
      counts.values.every(
        (modes) => modes.length == 6 && modes.values.every((n) => n > 0),
      ),
      isTrue,
    );
  });
  test('verified store access expires, empty restore clears it, errors do not extend it', () async {
    var now = DateTime.utc(2026, 10, 18, 10);
    final store = StoreFixture();
    final runtime = MembershipRuntime(
      gateway: store,
      demoLimitsEnabled: true,
      clock: () => now,
    );
    addTearDown(runtime.dispose);
    expect(runtime.hasFullStudyAccess, isFalse);
    runtime.setDemoPreview(true);
    runtime.setDemoPreview(false);
    expect(runtime.hasFullStudyAccess, isFalse);
    store.active = true;
    await runtime.refresh();
    expect(runtime.hasFullStudyAccess, isTrue);
    runtime.setDemoPreview(true);
    expect(runtime.hasVerifiedTestPurchase, isTrue);
    expect(runtime.hasFullStudyAccess, isFalse);
    runtime.setDemoPreview(false);
    expect(runtime.hasFullStudyAccess, isTrue);
    now = now.add(const Duration(hours: 1));
    store.offline = true;
    await runtime.refresh();
    expect(runtime.hasFullStudyAccess, isTrue);
    now = now.add(const Duration(hours: 24));
    expect(runtime.hasFullStudyAccess, isFalse);
    store.offline = false;
    await runtime.refresh();
    expect(runtime.hasFullStudyAccess, isTrue);
    store.active = false;
    await runtime.refresh();
    expect(runtime.hasFullStudyAccess, isFalse);
  });
  testWidgets(
    'direct exam route is locked for demo and does not start a test',
    (tester) async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final runtime = MembershipRuntime(
        gateway: StoreFixture(),
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      await tester.pumpWidget(
        MembershipScope(
          runtime: runtime,
          child: MaterialApp(
            home: MockExamScreen(
              db: db,
              blueprint: kaymakamMockBlueprints.first,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LockedStudyScreen), findsOneWidget);
      expect(
        find.text('Bölüm denemeleri için Tam Erişim gerekir.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'daily Mozaik and both free subjects at all levels open without Premium',
    (tester) async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await MobileContentPackageStore(db).install(
        MobileContentPackage.parse(
          File(BundledContent.assetPath).readAsStringSync(),
        ),
        expectedInstalledVersion: 0,
      );
      final runtime = MembershipRuntime(
        gateway: StoreFixture(),
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      for (final scenario in [
        for (final subject in freeWorkshopSubjects)
          for (final level in WorkshopLevel.values)
            (subject: subject, level: level, daily: false),
        (subject: 'Günlük Mozaik', level: WorkshopLevel.easy, daily: true),
        (subject: 'Ekonomi', level: WorkshopLevel.easy, daily: false),
      ]) {
        await tester.pumpWidget(
          MembershipScope(
            runtime: runtime,
            child: MaterialApp(
              home: WorkshopLevelScreen(
                key: ValueKey(scenario),
                db: db,
                subject: scenario.subject,
                user: currentLearnerId(),
                daily: scenario.daily,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (scenario.subject == 'Ekonomi') {
          expect(find.byType(LockedStudyScreen), findsOneWidget);
          expect(find.byType(SessionScreen), findsNothing);
        } else {
          expect(find.byType(LockedStudyScreen), findsNothing);
          if (!scenario.daily) {
            final label =
                '${scenario.level.value.toString().padLeft(2, '0')} · ${scenario.level.title}';
            await tester.scrollUntilVisible(find.text(label), 160);
            await tester.ensureVisible(find.text(label));
            await tester.pumpAndSettle();
            await tester.tap(find.text(label));
            await tester.pumpAndSettle();
          }
          final session = tester.widget<SessionScreen>(
            find.byType(SessionScreen),
          );
          expect(session.demoEligible, isTrue);
          expect(session.tasks.length, 20);
          expect(session.tasks.map((t) => t.id).toSet().length, 20);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
      expect(
        await db.customSelect('SELECT * FROM local_study_entries').get(),
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'locked subjects remain visible, open a dismissible offer and unlock after verified restore',
    (tester) async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await MobileContentPackageStore(db).install(
        MobileContentPackage.parse(
          File(BundledContent.assetPath).readAsStringSync(),
        ),
        expectedInstalledVersion: 0,
      );
      final store = StoreFixture();
      final runtime = MembershipRuntime(
        gateway: store,
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      await tester.pumpWidget(
        MembershipScope(
          runtime: runtime,
          child: MaterialApp(
            home: SubjectListScreen(
              db: db,
              syncService: SyncService(
                db,
                accessTokenProvider: () async => null,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Ekonomi'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Ekonomi'));
      await tester.pumpAndSettle();
      expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
      expect(find.byType(SessionScreen), findsNothing);
      await tester.ensureVisible(find.text('Ücretsiz devam et'));
      await tester.tap(find.text('Ücretsiz devam et'));
      await tester.pumpAndSettle();
      store.active = true;
      await runtime.refresh();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Ekonomi'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Ekonomi'));
      await tester.pumpAndSettle();
      expect(find.byType(SessionScreen), findsOneWidget);
      expect(find.byType(LockedStudyScreen), findsNothing);
      store.active = false;
      await runtime.refresh();
      await tester.pumpAndSettle();
      expect(find.byType(LockedStudyScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'demo pool is stable with no extra workshop IDs and guards direct study routes',
    (tester) async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await MobileContentPackageStore(db).install(
        MobileContentPackage.parse(
          File(BundledContent.assetPath).readAsStringSync(),
        ),
        expectedInstalledVersion: 0,
      );
      final runtime = MembershipRuntime(
        gateway: StoreFixture(),
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      late BuildContext scopeContext;
      await tester.pumpWidget(
        MembershipScope(
          runtime: runtime,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                scopeContext = context;
                return const Scaffold();
              },
            ),
          ),
        ),
      );
      final allowed = await allowedStudyIds(scopeContext, db);
      expect(allowed, isNotNull);
      expect(allowed!.length, 120);
      expect(await allowedStudyIds(scopeContext, db), allowed);
      final pool = await SessionBuilder(db).buildSession(
        type: SessionType.mockQuiz,
        subjectId: 'Anayasa Hukuku',
        limit: 2147483647,
      );
      final paid = pool.firstWhere((task) => !allowed.contains(task.id));
      await tester.pumpWidget(
        MembershipScope(
          runtime: runtime,
          child: MaterialApp(
            home: SessionScreen(
              tasks: [paid],
              userId: 'demo',
              moduleType: 'mockQuiz',
              onComplete: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LockedStudyScreen), findsOneWidget);
    },
  );
}
