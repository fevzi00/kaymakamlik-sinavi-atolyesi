import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:kaymakam_app/core/study_session_store.dart';
import 'package:kaymakam_app/features/session/study_launcher.dart';
import 'package:kaymakam_app/features/session/study_setup_screen.dart';

void main() {
  testWidgets(
    'mode headings omit question counts but keep readiness information',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StudySetupScreen(
            subject: 'Demo',
            initialPool: 'mockQuiz',
            loadAvailability: (_) async => {
              LearningMode.quiz: 3,
              LearningMode.compass: 3,
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('3 uygun soru'), findsNothing);
      await tester.scrollUntilVisible(find.text('Çalışmaya başla'), 300);
      expect(find.text('3 soruluk çalışma hazır.'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Çalışmaya başla'),
            )
            .onPressed,
        isNotNull,
      );
    },
  );
  testWidgets(
    'late result from previous pool cannot enable an empty current pool',
    (tester) async {
      final first = Completer<Map<LearningMode, int>>();
      await tester.pumpWidget(
        MaterialApp(
          home: StudySetupScreen(
            subject: 'Demo',
            initialPool: 'mockQuiz',
            loadAvailability: (pool) =>
                pool == 'mockQuiz' ? first.future : Future.value({}),
          ),
        ),
      );
      await tester.tap(find.text('Yanlışlarım'));
      await tester.pumpAndSettle();
      first.complete({LearningMode.quiz: 15});
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Çalışmaya başla'), 300);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Çalışmaya başla'),
            )
            .onPressed,
        isNull,
      );
      expect(
        find.textContaining('Bu havuzda seçili moda uygun soru yok'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'new study starts without a resume prompt despite an existing session',
    (tester) async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.contentObjects)
          .insert(
            const ContentObject(
              id: 'new',
              objectType: 'task',
              kind: 'single_choice',
              payload: '{"subject":"Demo","prompt":"Yeni soru","options":["A","B"],"correctOptionIndex":0}',
              versionTag: 'v1',
            ),
          );
      await StudySessionStore(db, 'local_user').save(
        SavedStudySession(
          subject: 'Eski konu',
          mode: 'mockQuiz',
          tasks: [
            SessionTask(
              id: 'old',
              task: const Task.trueFalse(statement: 'Eski soru', is_true: true),
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    chooseStudy(context, db, 'Demo', SessionType.mockQuiz),
                child: const Text('Başla'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Başla'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Çalışmaya başla'), 300);
      await tester.tap(find.text('Çalışmaya başla'));
      await tester.pumpAndSettle();
      expect(find.text('Yarım kalan çalışman var'), findsNothing);
      expect(find.text('Yeni soru'), findsOneWidget);
      expect(find.text('Eski soru'), findsNothing);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      expect((await db.select(db.userItemStates).get()).single.objectId, 'new');
      expect(tester.takeException(), isNull);
    },
  );
}
