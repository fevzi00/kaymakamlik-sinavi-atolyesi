import 'dart:io';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/core/study_backup.dart';
import 'package:kaymakam_app/features/mock/mock_builder.dart';
import 'package:kaymakam_app/features/mock/mock_exam_screen.dart';
import 'package:kaymakam_app/features/mock/mock_store.dart';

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

  test(
    'all four published-bank exams meet quotas without repeated IDs',
    () async {
      expect(kaymakamMockBlueprints.map((b) => b.total), [22, 38, 28, 12]);
      for (final blueprint in kaymakamMockBlueprints) {
        final tasks = await buildMock(db, blueprint);
        expect(tasks.length, blueprint.total);
        expect(tasks.map((t) => t.id).toSet().length, blueprint.total);
        expect(
          tasks.every(
            (t) => t.task is TaskSingleChoice && t.authoredMode == 'quiz',
          ),
          isTrue,
        );
        var offset = 0;
        for (final subject in blueprint.subjects) {
          final segment = tasks.skip(offset).take(subject.questions).toList();
          // Round-robin must cover distinct topics before drawing a second question.
          final topics = segment.map((t) => t.topic).toSet();
          expect(topics.length, greaterThan(1));
          offset += subject.questions;
        }
        final answers = tasks
            .map((t) => (t.task as TaskSingleChoice).correct_index)
            .cast<int?>()
            .toList();
        expect(gradeMock(tasks, answers).correct, blueprint.total);
        answers[0] = null;
        answers[1] =
            ((tasks[1].task as TaskSingleChoice).correct_index + 1) %
            (tasks[1].task as TaskSingleChoice).options.length;
        expect(gradeMock(tasks, answers), (
          correct: blueprint.total - 2,
          wrong: 1,
          blank: 1,
        ));
        expect(() => gradeMock(tasks, []), throwsArgumentError);
      }
    },
  );

  test('insufficient subject pool fails closed', () async {
    const blueprint = MockBlueprint('missing', 'Missing', '', [
      MockSubjectQuota('none', 'Missing', 12),
    ]);
    await expectLater(buildMock(db, blueprint), throwsStateError);
  });

  test(
    'result is idempotent, owner scoped, and survives backup restore',
    () async {
      final store = MockStore(db, 'local_user');
      final result = <String, dynamic>{
        'title': 'Ekonomi',
        'blueprint': 'economics',
        'date': '2026-10-14T12:00:00',
        'total': 12,
        'correct': 8,
        'wrong': 3,
        'blank': 1,
        'seconds': 500,
      };
      await store.save('same', result);
      await store.save('same', result);
      expect(await store.history(), hasLength(1));
      expect(await MockStore(db, 'other').history(), isEmpty);
      expect(validMockResult({...result, 'correct': 99}), isFalse);
      final backup = StudyBackup(db, 'local_user');
      final exported = await backup.export();
      await backup.restore(exported);
      expect(await store.history(), hasLength(1));
    },
  );

  testWidgets('answers stay hidden until completion, blank exam is saved', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MockExamScreen(db: db, blueprint: kaymakamMockBlueprints.last),
      ),
    );
    // Drift I/O must finish outside the widget test fake clock.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    expect(find.textContaining('Doğru cevap:'), findsNothing);
    await tester.scrollUntilVisible(find.text('Denemeyi bitir'), 400);
    await tester.tap(find.text('Denemeyi bitir'));
    await tester.pumpAndSettle();
    expect(
      find.text('12 soru boş. Bitirdikten sonra cevaplar değiştirilemez.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Bitir'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(await MockStore(db, 'local_user').history(), hasLength(1));
    await tester.scrollUntilVisible(find.textContaining('Doğru cevap:'), 400);
    expect(find.textContaining('Doğru cevap:'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
