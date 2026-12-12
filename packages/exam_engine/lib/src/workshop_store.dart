import 'dart:convert';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

import 'workshop.dart';
import 'learning_mode.dart';

class WorkshopRecord {
  final String subject;
  final DateTime date;
  final WorkshopLevel level;
  final int points;
  const WorkshopRecord(this.subject, this.date, this.level, this.points);
}

class WorkshopStore {
  final ExamDatabase db;
  final String user;
  WorkshopStore(this.db, this.user);
  List<LearningMode> get order =>
      db.exam == ContentExam.splLevel1 ? splWorkshopOrder : workshopOrder;
  Future<bool> save(
    String subject,
    WorkshopLevel level,
    List<LearningEvent> events, {
    bool daily = false,
  }) => db.transaction(() async {
    if (events.length != order.length ||
        events.any((e) => e.user_id != user) ||
        events.map((e) => e.id).toSet().length != events.length ||
        events.map((e) => e.object_id).toSet().length != events.length) {
      throw ArgumentError('Incomplete workshop or invalid owner');
    }
    for (final mode in order.toSet()) {
      if (events.where((e) => e.module_type == mode.name).length !=
          order.where((m) => m == mode).length) {
        throw ArgumentError('Invalid workshop order');
      }
    }
    // Stable first event key makes retries idempotent, including after navigation failure.
    final completed = events.last.created_at.toLocal();
    final key = daily
        ? 'daily_mosaic:${completed.year}-${completed.month.toString().padLeft(2, '0')}-${completed.day.toString().padLeft(2, '0')}'
        : 'workshop:${events.first.id}';
    await db.customInsert(
      'INSERT OR IGNORE INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
      variables: [
        Variable(user),
        Variable(key),
        Variable(
          jsonEncode({
            'subject': subject,
            'level': level.name,
            'date': events.last.created_at.toUtc().toIso8601String(),
            'points': workshopPoints(
              events,
              daily ? WorkshopLevel.easy : level,
            ),
            'version': 1,
          }),
        ),
      ],
    );
    // SQLite changes() identifies ignored duplicates, unlike last_insert_rowid.
    final changed =
        (await db.customSelect('SELECT changes() AS n').getSingle()).read<int>(
          'n',
        ) >
        0;
    if (changed) db.notifyUpdates({const TableUpdate('local_study_entries')});
    return changed;
  });

  Future<List<WorkshopRecord>> history({bool daily = false}) async {
    final rows = await db
        .customSelect(
          'SELECT payload FROM local_study_entries WHERE user_id = ? AND entry_key LIKE ?',
          variables: [
            Variable(user),
            Variable(daily ? 'daily_mosaic:%' : 'workshop:%'),
          ],
        )
        .get();
    final records = [
      for (final row in rows)
        (() {
          final data =
              jsonDecode(row.read<String>('payload')) as Map<String, dynamic>;
          return WorkshopRecord(
            data['subject'] as String,
            DateTime.parse(data['date'] as String).toLocal(),
            WorkshopLevel.values.byName(data['level'] as String),
            data['points'] as int,
          );
        })(),
    ];
    return records..sort((a, b) => b.date.compareTo(a.date));
  }
}
