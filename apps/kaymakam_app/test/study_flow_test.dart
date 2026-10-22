import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';

void main() {
  testWidgets('final answer stays visible until continue; callback runs once', (
    tester,
  ) async {
    var completions = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SessionScreen(
          userId: 'learner',
          moduleType: 'practice',
          tasks: [
            SessionTask(
              id: 'q1',
              task: const Task.trueFalse(
                statement: 'Test statement',
                is_true: true,
              ),
            ),
          ],
          onComplete: (events) async {
            completions++;
            expect(events.length, 1);
          },
        ),
      ),
    );
    await tester.tap(find.text('Doğru'));
    await tester.pumpAndSettle();
    expect(find.text('Doğru cevap!'), findsOneWidget);
    expect(completions, 0);
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();
    expect(completions, 1);
  });

  test(
    'answers persist once and mistakes remain isolated per learner',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.contentObjects)
          .insert(
            const ContentObject(
              id: 'q1',
              objectType: 'task',
              kind: 'true_false',
              payload: '{"statement":"Example","isTrue":true,"subject":"Demo"}',
              versionTag: 'demo',
            ),
          );
      final repository = ProgressRepository(db);
      final event = LearningEvent(
        id: 'event1',
        user_id: 'a',
        object_id: 'q1',
        module_type: 'practice',
        created_at: DateTime.now(),
        duration_ms: 100,
        is_correct: false,
        score: 0,
      );
      await repository.processEvents([event]);
      await repository.processEvents([event]);
      expect((await db.select(db.outboxEvents).get()).length, 1);
      final builder = SessionBuilder(db);
      expect(
        await builder.buildSession(type: SessionType.mistakes, userId: 'a'),
        hasLength(1),
      );
      expect(
        await builder.buildSession(type: SessionType.mistakes, userId: 'b'),
        isEmpty,
      );
      expect(
        await builder.buildSession(type: SessionType.learnNew, userId: 'a'),
        isEmpty,
      );
      await repository.processEvents([
        event.copyWith(id: 'event2', is_correct: true, score: 1),
      ]);
      expect(
        await builder.buildSession(type: SessionType.mistakes, userId: 'a'),
        isEmpty,
      );
      final state = (await db.select(db.userItemStates).get()).single;
      expect(state.consecutiveCorrects, 1);
    },
  );
}
