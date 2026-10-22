import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/features/dashboard/progress_screen.dart';
import 'package:kaymakam_app/features/workshop/mosaic_points_panel.dart';
import 'package:kaymakam_app/features/workshop/workshop_store.dart';
import 'package:exam_engine/exam_engine.dart';

void main() {
  late ExamDatabase db;
  setUp(() {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() => db.close());
  test('goal defaults, validates, persists and remains user scoped', () async {
    final goals = StudyGoalRepository(db);
    expect(await goals.load('a'), 20);
    await goals.save('a', 30);
    expect(await StudyGoalRepository(db).load('a'), 30);
    expect(await goals.load('b'), 20);
    await expectLater(goals.save('a', 0), throwsArgumentError);
    expect(await goals.load('a'), 30);
  });
  test('week includes seven local dates and synced events, excludes outsiders and future', () async {
    final now = DateTime(2026, 1, 3, 12);
    LearningEvent event(
      String id,
      DateTime time, {
      String user = 'a',
      String mode = 'quiz',
    }) => LearningEvent(
      id: id,
      user_id: user,
      object_id: 'q',
      module_type: mode,
      created_at: time.toUtc(),
      duration_ms: 50,
      is_correct: true,
      score: 1,
    );
    await OutboxRepository(db).saveEvents([
      event('before', DateTime(2025, 12, 27, 23, 59)),
      event('first', DateTime(2025, 12, 28)),
      event('last', now, mode: 'recall'),
      event('other', now, user: 'b'),
      event('future', DateTime(2026, 1, 3, 13)),
    ]);
    await OutboxRepository(db).markAsSynced(['first', 'last']);
    final summary = await StudySummaryRepository(db).load('a', at: now);
    expect(summary.week.length, 7);
    expect(summary.week.first.date, DateTime(2025, 12, 28));
    expect(summary.week.first.answers, 1);
    expect(summary.week.last.answers, 1);
    expect(summary.weeklyAnswers, 2);
    expect(summary.activeDays, 2);
    expect(summary.selfRatedAnswers, 1);
    expect(summary.todayAnswers, 1);
  });
  test(
    'goal changes trigger summary stream refresh without a new answer',
    () async {
      final values = <StudySummary>[];
      final subscription = StudySummaryRepository(db)
          .watch('a')
          .listen(values.add);
      addTearDown(subscription.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await StudyGoalRepository(db).save('a', 50);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(values.first.dailyGoal, 20);
      expect(values.last.dailyGoal, 50);
      expect(values.last.todayAnswers, 0);
    },
  );
  testWidgets('Mozaik points update separately and isolate the learner', (
    tester,
  ) async {
    List<LearningEvent> events(String user, String prefix) => [
      for (var i = 0; i < workshopOrder.length; i++)
        LearningEvent(
          id: '$prefix-$i',
          user_id: user,
          object_id: 'existing-$i',
          module_type: workshopOrder[i].name,
          created_at: DateTime(2026, 10, 18, 12),
          duration_ms: 1,
          is_correct: true,
          score: 1,
        ),
    ];
    await WorkshopStore(
      db,
      'owner',
    ).save('Anayasa Hukuku', WorkshopLevel.medium, events('owner', 'regular'));
    await WorkshopStore(
      db,
      'other',
    ).save('Anayasa Hukuku', WorkshopLevel.hard, events('other', 'outsider'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MosaicPointsPanel(db: db, user: 'owner'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('400'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('600'), findsNothing);
    await WorkshopStore(db, 'owner').save(
      'Günlük Mozaik',
      WorkshopLevel.easy,
      events('owner', 'daily'),
      daily: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('400'), findsOneWidget);
    expect(find.text('200'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'goal editor saves and updates progress screen on narrow layout',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(home: ProgressScreen(db: db)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10 cevap'));
      await tester.pumpAndSettle();
      expect(await StudyGoalRepository(db).load('local_user'), 10);
      for (var i = 0; i < 20 && find.text('%0').evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('%0'), findsWidgets);
      await tester.scrollUntilVisible(find.text('%0').first, 200);
      expect(find.text('Bugün 0 / 10 cevap'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('0 cevap · 0 aktif gün'),
        50,
        maxScrolls: 60,
      );
      expect(find.text('0 cevap · 0 aktif gün'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
