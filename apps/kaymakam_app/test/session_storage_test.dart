import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:kaymakam_app/core/study_session_store.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';

void main() {
  final tasks = [
    SessionTask(
      id: 'first',
      task: const Task.trueFalse(statement: 'First question', is_true: true),
    ),
    SessionTask(
      id: 'second',
      task: const Task.trueFalse(statement: 'Second question', is_true: false),
    ),
  ];
  final answer = LearningEvent(
    id: 'event',
    user_id: 'learner',
    object_id: 'first',
    module_type: 'mockQuiz',
    created_at: DateTime.now(),
    duration_ms: 10,
    is_correct: true,
    score: 1,
  );

  test(
    'saved session and bookmarks survive database close and remain private',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'study-storage-test-',
      );
      final file = File('${directory.path}/study.sqlite');
      var db = ExamDatabase.forTesting(NativeDatabase(file));
      try {
        final store = StudySessionStore(db, 'learner');
        await store.save(
          SavedStudySession(
            subject: 'Demo',
            mode: 'mockQuiz',
            tasks: tasks,
            events: [answer],
          ),
        );
        await store.setBookmark('second', true);
        await db.close();
        db = ExamDatabase.forTesting(NativeDatabase(file));
        final reopened = StudySessionStore(db, 'learner');
        final saved = (await reopened.load())!;
        expect(saved.tasks.map((e) => e.id), ['first', 'second']);
        expect(saved.events.single.id, 'event');
        expect(
          ModuleSession(
            userId: 'learner',
            moduleType: 'mockQuiz',
            tasks: saved.tasks,
            initialEvents: saved.events,
          ).state.currentTask!.id,
          'second',
        );
        expect(await reopened.bookmarks(), {'second'});
        expect(await StudySessionStore(db, 'other').load(), isNull);
        expect(await StudySessionStore(db, 'other').bookmarks(), isEmpty);
        await reopened.setBookmark('second', false);
        expect(await reopened.bookmarks(), isEmpty);
        await reopened.clear();
        expect(await reopened.load(), isNull);
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'v2 migration preserves content and creates local study storage',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'study-migration-test-',
      );
      final file = File('${directory.path}/study.sqlite');
      var db = ExamDatabase.forTesting(NativeDatabase(file));
      try {
        await db
            .into(db.contentObjects)
            .insert(
              const ContentObject(
                id: 'q',
                objectType: 'task',
                kind: 'true_false',
                payload:
                    '{"subject":"Demo","statement":"Example","is_true":true}',
                versionTag: 'v1',
              ),
            );
        await db.customStatement('DROP TABLE local_study_entries');
        await db.customStatement('PRAGMA user_version = 2');
        await db.close();
        db = ExamDatabase.forTesting(NativeDatabase(file));
        expect((await db.select(db.contentObjects).get()).single.id, 'q');
        await StudySessionStore(db, 'learner').setBookmark('q', true);
        final result = await SessionBuilder(db)
            .buildSession(type: SessionType.mockQuiz, allowedIds: {'q'});
        expect(result.single.id, 'q');
        expect(
          await SessionBuilder(db)
              .buildSession(type: SessionType.mockQuiz, allowedIds: {}),
          isEmpty,
        );
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );

  testWidgets(
    'restored session starts at unanswered question and can bookmark it',
    (tester) async {
      String? marked;
      var completed = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(
            tasks: tasks,
            initialEvents: [answer],
            userId: 'learner',
            moduleType: 'mockQuiz',
            onBookmark: (id, selected) async {
              marked = selected ? id : null;
            },
            onCheckpoint: (_) async {},
            onComplete: (events) async {
              completed++;
              expect(events.length, 2);
            },
          ),
        ),
      );
      expect(find.text('Second question'), findsOneWidget);
      await tester.tap(find.byTooltip('Soruyu işaretle'));
      await tester.pumpAndSettle();
      expect(marked, 'second');
      expect(find.byTooltip('İşareti kaldır'), findsOneWidget);
      await tester.tap(find.text('Yanlış'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam et'));
      await tester.pumpAndSettle();
      expect(completed, 1);
    },
  );
}
