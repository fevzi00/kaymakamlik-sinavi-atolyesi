import 'package:data_layer/data_layer.dart';
import 'package:core/core.dart';
import 'package:drift/drift.dart';

import 'mastery_calculator.dart';
import 'srs_scheduler.dart';

class ProgressRepository {
  final ExamDatabase db;

  ProgressRepository(this.db);

  Future<void> processEvents(List<LearningEvent> events) async {
    await db.transaction(() async {
      for (var event in events) {
        final existing = await (db.select(
          db.outboxEvents,
        )..where((t) => t.id.equals(event.id))).getSingleOrNull();
        if (existing != null) continue;
        // 1. Fetch current state
        final query = db.select(db.userItemStates)
          ..where(
            (t) => Expression.and([
              t.objectId.equals(event.object_id),
              t.userId.equals(event.user_id),
            ]),
          );
        final currentStateData = await query.getSingleOrNull();

        UserItemState currentState;
        if (currentStateData == null) {
          currentState = UserItemState(
            id: '${event.user_id}_${event.object_id}',
            userId: event.user_id,
            objectId: event.object_id,
            masteryScore: 0.0,
            consecutiveCorrects: 0,
            updatedAt: DateTime.now(),
          );
        } else {
          currentState = currentStateData;
        }

        // 2. Calculate new mastery
        var newState = MasteryCalculator.calculate(currentState, event);

        // 3. Schedule next review
        newState = SrsScheduler.scheduleNextReview(newState);

        // 4. Save to db
        await db.into(db.userItemStates).insertOnConflictUpdate(newState);
        await OutboxRepository(db).saveEvents([event]);
      }
    });
  }
}
