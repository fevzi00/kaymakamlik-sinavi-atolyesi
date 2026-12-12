import 'dart:io';
import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_ui/study_ui.dart' show MockQuestionSheet;
import 'package:kaymakam_app/features/mock/prepared_mocks.dart';
import 'package:kaymakam_app/features/mock/mock_catalog_screen.dart';
import 'package:kaymakam_app/features/mock/mock_exam_screen.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/study_access.dart';

void main() {
  late ExamDatabase db;
  setUp(() async {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
    final pack = MobileContentPackage.parse(
      File('assets/content/approved-kaymakam.json').readAsStringSync(),
    );
    await MobileContentPackageStore(db)
        .install(pack, expectedInstalledVersion: 0);
  });
  tearDown(() => db.close());

  test('all 20 fixed papers run with the exact saved order, no duplicate questions and all quotas', () async {
    final source = File(preparedMockAsset).readAsStringSync();
    final manifest = PreparedMockBank.parse(source);
    final approved = jsonDecode(
      File('assets/content/approved-kaymakam.json').readAsStringSync(),
    ) as Map;
    expect(
      (jsonDecode(source) as Map)['sourceContentChecksum'],
      approved['checksum'],
    );
    final fingerprints = <String>{};
    for (var number = 1; number <= preparedMockCount; number++) {
      final tasks = await buildPreparedMock(db, number);
      expect(tasks.map((t) => t.id), manifest.questionIds[number - 1]);
      expect(tasks.length, 100);
      expect(tasks.map((t) => t.id).toSet().length, 100);
      fingerprints.add(tasks.map((t) => t.id).join('|'));
    }
    expect(fingerprints.length, 20);
    expect(
      (await buildPreparedMock(db, 1)).map((t) => t.id),
      manifest.questionIds.first,
    );
    await expectLater(buildPreparedMock(db, 21), throwsRangeError);
  });

  testWidgets(
    'first two papers open for free; paper three is guarded on a direct route',
    (tester) async {
      final runtime = MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      Widget app(Widget home) => MembershipScope(
        runtime: runtime,
        child: MaterialApp(home: home),
      );
      await tester.pumpWidget(app(MockCatalogScreen(db: db)));
      expect(find.text('Ücretsiz'), findsWidgets);
      await tester.ensureVisible(find.byKey(const ValueKey('start-mock-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('start-mock-1')));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LockedStudyScreen), findsNothing);
      expect(find.text('Deneme 1'), findsOneWidget);
      expect(find.byType(MockQuestionSheet), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      await tester.tap(find.text('Soru haritası'));
      await tester.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNWidgets(100));
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, '100'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, '100'));
      await tester.pumpAndSettle();
      expect(find.text('Soru 100 / 100'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        app(
          MockExamScreen(
            db: db,
            blueprint: preparedMockBlueprint(2),
            preparedExamNumber: 2,
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LockedStudyScreen), findsNothing);
      expect(find.text('Deneme 2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        app(
          MockExamScreen(
            db: db,
            blueprint: preparedMockBlueprint(3),
            preparedExamNumber: 3,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LockedStudyScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
