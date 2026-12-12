import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:data_layer/data_layer.dart';
import 'package:learning_progress/learning_progress.dart';

void main() {
  test(
    'an empty bank does not imply completion or include another learner',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final now = DateTime(2026, 10, 23, 12);
      for (final owner in ['local', 'other']) {
        await db
            .into(db.outboxEvents)
            .insert(
              OutboxEvent(
                id: owner,
                userId: owner,
                objectId: 'test-id',
                moduleType: 'quiz',
                createdAt: now,
                durationMs: 100,
                isCorrect: true,
                score: 1,
                synced: false,
              ),
            );
      }
      final summary = await StudySummaryRepository(db).load('local', at: now);
      expect(summary.todayAnswers, 1);
      expect(summary.subjects, isEmpty);
      expect(summary.total, 0);
      expect(summary.dailyMosaicCompleted, false);
      expect(summary.dailyMosaicStreak, 0);
    },
  );
}
