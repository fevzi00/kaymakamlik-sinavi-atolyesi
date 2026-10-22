import 'dart:io';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/features/workshop/workshop_store.dart';
import 'package:kaymakam_app/features/session/session_result_screen.dart';
import 'package:kaymakam_app/core/study_backup.dart';

void main() {
  late ExamDatabase db;
  setUp(() => db = ExamDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  List<LearningEvent> events(
    String id,
    DateTime date, {
    String user = 'local_user',
  }) => [
    for (var i = 0; i < workshopOrder.length; i++)
      LearningEvent(
        id: '$id-$i',
        user_id: user,
        object_id: 'existing-$i',
        module_type: workshopOrder[i].name,
        created_at: date,
        duration_ms: 10,
        is_correct: true,
        score: 1,
      ),
  ];

  test(
    'published bank uses exact quotas and reports two known advanced shortages',
    () async {
      final pack = MobileContentPackage.parse(
        File('assets/content/approved-kaymakam.json').readAsStringSync(),
      );
      await MobileContentPackageStore(db)
          .install(pack, expectedInstalledVersion: 0);
      final subjects = (await StudySummaryRepository(db).load('local_user'))
          .subjects;
      final shortages = <String>[];
      for (final subject in subjects) {
        final pool = await SessionBuilder(db).buildSession(
          type: SessionType.mockQuiz,
          subjectId: subject.name,
          limit: 10000,
        );
        for (final level in WorkshopLevel.values) {
          if (workshopMissing(pool, level).isNotEmpty) {
            shortages.add('${subject.name}/${level.name}');
            expect(() => buildWorkshop(pool, level), throwsStateError);
            continue;
          }
          final tasks = buildWorkshop(pool, level);
          expect(tasks, hasLength(20), reason: '${subject.name} ${level.name}');
          expect(tasks.map((t) => t.id).toSet(), hasLength(20));
          expect(
            tasks.map((t) => t.presentationMode),
            unorderedEquals(workshopOrder.map((m) => m.name)),
          );
          expect(
            tasks.every((t) => t.authoredMode == t.presentationMode),
            true,
          );
        }
      }
      expect(
        shortages,
        unorderedEquals([
          'Türkiye’de Mahalli İdareler/hard',
          'Türkiye’nin Sosyo-Ekonomik Yapısı/hard',
        ]),
      );
      final all = await SessionBuilder(db)
          .buildSession(type: SessionType.mockQuiz, limit: 10000);
      final daily = buildWorkshop(all, null);
      expect(daily, hasLength(20));
      expect(daily.map((t) => t.id).toSet(), hasLength(20));
    },
  );

  test(
    'daily completion is once per day, separate from workshops and backed up',
    () async {
      final store = WorkshopStore(db, 'local_user');
      final date = DateTime(2026, 10, 14, 12);
      final first = events('first', date);
      await expectLater(
        store.save(
          'Daily',
          WorkshopLevel.easy,
          first.take(19).toList(),
          daily: true,
        ),
        throwsArgumentError,
      );
      expect(
        (await StudySummaryRepository(
          db,
        ).load('local_user', at: date)).dailyMosaicCompleted,
        false,
      );
      expect(
        await store.save('Daily', WorkshopLevel.easy, first, daily: true),
        true,
      );
      expect(
        await store.save('Daily', WorkshopLevel.easy, first, daily: true),
        false,
      );
      expect(
        await store.save(
          'Daily',
          WorkshopLevel.hard,
          events('second', date),
          daily: true,
        ),
        false,
      );
      expect(await store.history(), isEmpty);
      expect((await store.history(daily: true)).single.points, 200);
      await store.save('Normal', WorkshopLevel.medium, events('normal', date));
      expect((await store.history()).single.points, 400);
      expect(await WorkshopStore(db, 'other').history(daily: true), isEmpty);
      var summary = await StudySummaryRepository(db)
          .load('local_user', at: date);
      expect(summary.dailyMosaicCompleted, true);
      expect(summary.dailyMosaicStreak, 1);
      final next = DateTime(2026, 10, 15, 12);
      summary = await StudySummaryRepository(db).load('local_user', at: next);
      expect(summary.dailyMosaicCompleted, false);
      expect(summary.dailyMosaicStreak, 1);
      await store.save(
        'Daily',
        WorkshopLevel.easy,
        events('tomorrow', next),
        daily: true,
      );
      expect(
        (await StudySummaryRepository(
          db,
        ).load('local_user', at: next)).dailyMosaicStreak,
        2,
      );
      expect(
        (await StudySummaryRepository(
          db,
        ).load('local_user', at: DateTime(2026, 10, 17))).dailyMosaicStreak,
        0,
      );
      final backup = StudyBackup(db, 'local_user');
      await backup.restore(await backup.export());
      expect(await store.history(daily: true), hasLength(2));
    },
  );

  testWidgets('daily result announces completed mission and streak', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SessionResultScreen(
          events: events('ui', DateTime(2026, 10, 14)),
          workshopScore: 200,
          workshopLevel: 'Günlük görev',
          dailyStreak: 3,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Günlük görev tamamlandı!'), findsOneWidget);
    expect(find.text('3 günlük Mozaik serisi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
