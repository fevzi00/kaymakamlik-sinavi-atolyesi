import 'dart:convert';
import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'database.dart';

class OutboxRepository {
  final ExamDatabase db;
  OutboxRepository(this.db);

  Future<void> saveEvents(List<LearningEvent> events) async {
    await db.batch((batch) {
      batch.insertAll(
        db.outboxEvents,
        events.map((e) => OutboxEvent(
          id: e.id,
          userId: e.user_id,
          objectId: e.object_id,
          moduleType: e.module_type,
          createdAt: e.created_at,
          durationMs: e.duration_ms,
          isCorrect: e.is_correct,
          score: e.score,
          meta: e.meta != null ? jsonEncode(e.meta) : null,
          synced: false,
        )),
      );
    });
  }

  Future<List<LearningEvent>> getUnsyncedEvents() async {
    final rows = await (db.select(db.outboxEvents)..where((t) => t.synced.equals(false))).get();
    return rows.map((row) => LearningEvent(
      id: row.id,
      user_id: row.userId,
      object_id: row.objectId,
      module_type: row.moduleType,
      created_at: row.createdAt,
      duration_ms: row.durationMs,
      is_correct: row.isCorrect,
      score: row.score,
      meta: row.meta != null ? jsonDecode(row.meta!) : null,
    )).toList();
  }

  Future<void> markAsSynced(List<String> eventIds) async {
    await (db.update(db.outboxEvents)..where((t) => t.id.isIn(eventIds))).write(
      const OutboxEventsCompanion(synced: Value(true)),
    );
  }
}
