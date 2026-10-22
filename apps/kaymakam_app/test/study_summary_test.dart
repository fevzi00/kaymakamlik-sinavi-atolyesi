import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:learning_progress/learning_progress.dart';

void main() {
  test('summary counts local day, retains synced history, separates users and coverage', () async {
    final db = ExamDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime(2026, 10, 8, 12);
    for (final id in ['q1', 'q2']) {
      await db
          .into(db.contentObjects)
          .insert(
            ContentObject(
              id: id,
              objectType: 'task',
              kind: 'true_false',
              payload:
                  '{"subject":"Demo","statement":"Example","is_true":true}',
              versionTag: 'v1',
            ),
          );
    }
    final progress = ProgressRepository(db);
    LearningEvent answer(String id, String user, DateTime at) => LearningEvent(
      id: id,
      user_id: user,
      object_id: 'q1',
      module_type: 'practice',
      created_at: at,
      duration_ms: 1000,
      is_correct: true,
      score: 1,
    );
    await progress.processEvents([
      answer('yesterday', 'a', DateTime(2026, 10, 7, 23, 59)),
      answer('midnight', 'a', DateTime(2026, 10, 8)),
      answer('today', 'a', now),
      answer('other-user', 'b', now),
    ]);
    await db
        .update(db.outboxEvents)
        .write(const OutboxEventsCompanion(synced: Value(true)));
    final repository = StudySummaryRepository(db);
    final summary = await repository.load('a', at: now);
    expect(summary.todayAnswers, 2);
    expect(summary.todayCorrect, 2);
    expect(summary.subjects.single.coverage, .5);
    expect(summary.total, 2);
    expect((await repository.load('b', at: now)).todayAnswers, 1);
    expect(
      (await repository.load('a', at: DateTime(2026, 10, 9))).todayAnswers,
      0,
    );
    expect(
      (await repository.load('new-user', at: now)).subjects.single.coverage,
      0,
    );
  });

  test('watch emits a fresh summary after answers are stored', () async {
    final db = ExamDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final stream = StudySummaryRepository(db).watch('a');
    final values = <StudySummary>[];
    final subscription = stream.listen(values.add);
    addTearDown(subscription.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await ProgressRepository(db).processEvents([
      LearningEvent(
        id: 'e',
        user_id: 'a',
        object_id: 'q',
        module_type: 'practice',
        created_at: DateTime.now(),
        duration_ms: 0,
        is_correct: false,
        score: 0,
      ),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(values.first.todayAnswers, 0);
    expect(values.last.todayAnswers, 1);
  });
}
