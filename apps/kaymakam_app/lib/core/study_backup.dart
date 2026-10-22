import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';
import 'package:exam_engine/exam_engine.dart';

import 'study_session_store.dart';
import '../features/mock/mock_store.dart';

/// A local archive, not a content package or a purchase entitlement.
class StudyBackup {
  final ExamDatabase db;
  final String owner;
  StudyBackup(this.db, this.owner);

  Future<String> export() => db.transaction(() async {
    final events = await (db.select(
      db.outboxEvents,
    )..where((t) => t.userId.equals(owner))).get();
    final states = await (db.select(
      db.userItemStates,
    )..where((t) => t.userId.equals(owner))).get();
    final entries = await db
        .customSelect(
          'SELECT entry_key, payload FROM local_study_entries WHERE user_id = ?',
          variables: [Variable(owner)],
        )
        .get();
    return jsonEncode({
      'format': 'kaymakam-study-backup',
      'version': 1,
      'owner': owner,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'events': events.map((e) => e.toJson()).toList(),
      'states': states.map((s) => s.toJson()).toList(),
      'entries': entries
          .map(
            (e) => {
              'key': e.read<String>('entry_key'),
              'payload': e.read<String>('payload'),
            },
          )
          .toList(),
    });
  });

  /// Exact-owner restore only. Never overwrites a different learner's record.
  Future<void> restore(String raw) async {
    if (utf8.encode(raw).length > 20 * 1024 * 1024) {
      throw const FormatException('Yedek en fazla 20 MB olabilir.');
    }
    final data = jsonDecode(raw);
    if (data is! Map ||
        data['format'] != 'kaymakam-study-backup' ||
        data['version'] != 1 ||
        data['owner'] != owner) {
      throw const FormatException(
        'Yedek biçimi veya kullanıcı kimliği uyuşmuyor.',
      );
    }
    final events = (data['events'] as List)
        .map((e) => OutboxEvent.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final states = (data['states'] as List)
        .map((s) => UserItemState.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList();
    final entries = (data['entries'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    if (events.any((e) => e.userId != owner) ||
        states.any((s) => s.userId != owner) ||
        events.map((e) => e.id).toSet().length != events.length ||
        states.map((s) => s.id).toSet().length != states.length ||
        entries.map((e) => e['key']).toSet().length != entries.length) {
      throw const FormatException('Yedek kayıtları uyuşmuyor.');
    }
    for (final entry in entries) {
      if (entry['key'] is! String ||
          (entry['key'] as String).isEmpty ||
          entry['payload'] is! String) {
        throw const FormatException('Geçersiz çalışma kaydı.');
      }
      final value = jsonDecode(entry['payload'] as String);
      final key = entry['key'] as String;
      bool valid = false;
      if (key == 'bookmarks') {
        valid = value is List && value.every((v) => v is String);
      } else if (key == 'daily_goal') {
        valid = value is int && [5, 10, 20, 30, 50].contains(value);
      } else if (key == 'knowledge-flow-saved-v1') {
        valid =
            value is Map &&
            value.values.every(
              (v) => v is String && DateTime.tryParse(v) != null,
            );
      } else if (key == 'session' && value is Map<String, dynamic>) {
        final session = SavedStudySession.fromJson(value);
        valid = session.events.every((e) => e.user_id == owner);
      } else if (key.startsWith('mock:') && value is Map) {
        valid = validMockResult(value);
      } else if ((key.startsWith('workshop:') ||
              key.startsWith('daily_mosaic:')) &&
          value is Map) {
        valid =
            value['subject'] is String &&
            value['points'] is int &&
            value['date'] is String &&
            DateTime.tryParse(value['date']) != null &&
            WorkshopLevel.values.any((level) => level.name == value['level']);
      }
      if (!valid) {
        throw const FormatException(
          'Yedekte desteklenmeyen veya bozuk çalışma kaydı var.',
        );
      }
    }
    await db.transaction(() async {
      final otherEvents = await (db.select(
        db.outboxEvents,
      )..where((t) => t.userId.equals(owner).not())).get();
      final otherStates = await (db.select(
        db.userItemStates,
      )..where((t) => t.userId.equals(owner).not())).get();
      if (otherEvents.any((e) => events.any((x) => x.id == e.id)) ||
          otherStates.any((s) => states.any((x) => x.id == s.id))) {
        throw const FormatException(
          'Başka kullanıcıya ait kayıtla çakışma var.',
        );
      }
      await (db.delete(
        db.outboxEvents,
      )..where((t) => t.userId.equals(owner))).go();
      await (db.delete(
        db.userItemStates,
      )..where((t) => t.userId.equals(owner))).go();
      await db.customStatement(
        'DELETE FROM local_study_entries WHERE user_id = ?',
        [owner],
      );
      await db.batch((b) {
        b.insertAll(db.outboxEvents, events);
        b.insertAll(db.userItemStates, states);
      });
      for (final e in entries) {
        await db.customStatement(
          'INSERT INTO local_study_entries (user_id,entry_key,payload) VALUES (?,?,?)',
          [owner, e['key'], e['payload']],
        );
      }
      db.notifyUpdates({const TableUpdate('local_study_entries')});
    });
  }
}
