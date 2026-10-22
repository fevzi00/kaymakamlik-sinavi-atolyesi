import 'dart:convert';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:exam_engine/exam_engine.dart';

class SavedStudySession {
  final String subject, mode;
  final LearningMode? learningMode;
  final List<SessionTask> tasks;
  final List<LearningEvent> events;
  SavedStudySession({
    required this.subject,
    required this.mode,
    required this.tasks,
    this.events = const [],
    this.learningMode,
  });
  Map<String, dynamic> toJson() => {
    'subject': subject,
    'mode': mode,
    'learningMode': learningMode?.name,
    'tasks': [
      for (final t in tasks)
        {
          'id': t.id,
          'task': t.task.toJson(),
          'explanation': t.explanation,
          'blankOptions': t.blankOptions,
          'difficulty': t.difficulty,
          'presentationMode': t.presentationMode,
          'authoredMode': t.authoredMode,
          'topic': t.topic,
          'subtopic': t.subtopic,
          'sourceTitle': t.sourceTitle,
          'sourceLocation': t.sourceLocation,
          'sourceReference': t.sourceReference,
        },
    ],
    'events': [for (final e in events) e.toJson()],
  };
  factory SavedStudySession.fromJson(Map<String, dynamic> json) {
    final tasks = [
      for (final t in json['tasks'] as List)
        SessionTask(
          id: t['id'] as String,
          task: Task.fromJson(Map<String, dynamic>.from(t['task'] as Map)),
          explanation: t['explanation'] as String?,
          blankOptions: List<String>.from(t['blankOptions'] ?? const []),
          difficulty: t['difficulty'] as int?,
          presentationMode: t['presentationMode'] as String?,
          authoredMode: t['authoredMode'] as String?,
          topic: t['topic'] as String?,
          subtopic: t['subtopic'] as String?,
          sourceTitle: t['sourceTitle'] as String?,
          sourceLocation: t['sourceLocation'] as String?,
          sourceReference: t['sourceReference'] as String?,
        ),
    ];
    final events = [
      for (final e in json['events'] as List)
        LearningEvent.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
    final learningMode = json['learningMode'] == null
        ? null
        : LearningMode.values.byName(json['learningMode'] as String);
    if (learningMode != null &&
        tasks.any((t) => !acceptsLearningMode(t, learningMode))) {
      throw const FormatException('Task does not support saved learning mode');
    }
    if (tasks.isEmpty || events.length > tasks.length) {
      throw const FormatException('Invalid session');
    }
    for (var i = 0; i < events.length; i++) {
      if (events[i].object_id != tasks[i].id) {
        throw const FormatException('Invalid answer order');
      }
    }
    return SavedStudySession(
      subject: json['subject'] as String,
      mode: json['mode'] as String,
      learningMode: learningMode,
      tasks: tasks,
      events: events,
    );
  }
}

class StudySessionStore {
  final ExamDatabase db;
  final String userId;
  StudySessionStore(this.db, this.userId);
  Future<void> _write(String key, Object value) => db.customStatement(
    'INSERT OR REPLACE INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
    [userId, key, jsonEncode(value)],
  );
  Future<String?> _read(String key) async {
    final row = await db
        .customSelect(
          'SELECT payload FROM local_study_entries WHERE user_id = ? AND entry_key = ?',
          variables: [Variable(userId), Variable(key)],
        )
        .getSingleOrNull();
    return row?.read<String>('payload');
  }

  Future<void> save(SavedStudySession session) =>
      _write('session', session.toJson());
  Future<SavedStudySession?> load() async {
    final payload = await _read('session');
    if (payload == null) return null;
    final session = SavedStudySession.fromJson(
      jsonDecode(payload) as Map<String, dynamic>,
    );
    if (session.events.any((e) => e.user_id != userId)) {
      throw const FormatException('Session owner mismatch');
    }
    return session;
  }

  Future<void> clear() => db.customStatement(
    'DELETE FROM local_study_entries WHERE user_id = ? AND entry_key = ?',
    [userId, 'session'],
  );
  Future<Set<String>> bookmarks() async {
    final value = await _read('bookmarks');
    return value == null ? {} : Set<String>.from(jsonDecode(value) as List);
  }

  Future<void> setBookmark(String id, bool selected) =>
      db.transaction(() async {
        final ids = await bookmarks();
        if (selected) {
          ids.add(id);
        } else {
          ids.remove(id);
        }
        await _write('bookmarks', ids.toList());
      });
}
