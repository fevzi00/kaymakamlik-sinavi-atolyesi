import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:kaymakam_app/core/study_session_store.dart';
import 'package:kaymakam_app/features/session/widgets/active_learning_widget.dart';
import 'package:kaymakam_app/features/session/study_setup_screen.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';

void main() {
  const card = Task.flashcard(front: 'Kavram nedir?', back: 'Referans tanım');
  const quiz = Task.singleChoice(
    prompt: 'Hangisi?',
    options: ['A', 'B'],
    correct_index: 1,
  );
  test(
    'six modes distinguish formats from pools and retain safe recall prompts',
    () {
      expect(kaymakamLearningModes.length, 6);
      expect(kaymakamLearningModes, isNot(contains(LearningMode.comparison)));
      expect(LearningMode.recall.accepts(card), true);
      expect(LearningMode.recall.accepts(quiz), false);
      expect(LearningMode.compass.accepts(quiz), true);
      expect(LearningMode.compass.accepts(card), false);
      expect(LearningMode.quiz.accepts(quiz), true);
    },
  );
  test('learning mode survives saved session; legacy sessions still load', () {
    final session = SavedStudySession(
      subject: 'Demo',
      mode: 'bookmarks',
      learningMode: LearningMode.recall,
      tasks: [SessionTask(id: 'q', task: card)],
    );
    final json = session.toJson();
    expect(SavedStudySession.fromJson(json).learningMode, LearningMode.recall);
    json.remove('learningMode');
    expect(SavedStudySession.fromJson(json).learningMode, isNull);
    json['learningMode'] = 'compass';
    expect(() => SavedStudySession.fromJson(json), throwsFormatException);
  });
  test(
    'mode filtering precedes limit and never bypasses bookmark filter',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      for (var i = 0; i < 10; i++) {
        await db
            .into(db.contentObjects)
            .insert(
              ContentObject(
                id: 'tf$i',
                objectType: 'task',
                kind: 'true_false',
                payload: '{"statement":"Test","is_true":true}',
                versionTag: 'v1',
              ),
            );
      }
      await db
          .into(db.contentObjects)
          .insert(
            const ContentObject(
              id: 'card',
              objectType: 'task',
              kind: 'flashcard',
              payload: '{"front":"Q","back":"A"}',
              versionTag: 'v1',
            ),
          );
      final builder = SessionBuilder(db);
      expect(
        (await builder.buildSession(
          type: SessionType.mockQuiz,
          learningMode: LearningMode.recall,
          limit: 1,
        )).single.id,
        'card',
      );
      expect(
        await builder.buildSession(
          type: SessionType.mockQuiz,
          learningMode: LearningMode.recall,
          allowedIds: {'tf0'},
        ),
        isEmpty,
      );
      expect(
        await builder.buildSession(type: SessionType.mockQuiz, limit: 0),
        isEmpty,
      );
    },
  );
  test('compass distinguishes confident errors from uncertainty', () {
    expect(compassFeedback(false, 2), contains('Kör nokta'));
    expect(compassFeedback(false, 0), contains('Gelişim alanı'));
    expect(compassFeedback(true, 2), contains('Sağlam karar'));
  });
  testWidgets(
    'recall hides reference until retrieval and reports self assessment once',
    (tester) async {
      final answers = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RecallWidget(task: card, onAnswer: answers.add),
            ),
          ),
        ),
      );
      expect(find.text('Referans tanım'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Referans cevabı aç'));
      await tester.pumpAndSettle();
      expect(find.text('Referans tanım'), findsOneWidget);
      await tester.tap(find.text('Cevabım örtüşüyor'));
      await tester.pump();
      expect(answers, [true]);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'compass requires only choice and confidence without a reason field',
    (tester) async {
      final answers = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CompassWidget(
                task: quiz as TaskSingleChoice,
                onAnswer: (answer, confidence) {
                  answers.add(answer);
                  expect(confidence, 2);
                },
              ),
            ),
          ),
        ),
      );
      expect(find.text('B açıklaması'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Pusulamı kontrol et'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('A'));
      await tester.tap(find.text('Eminim'));
      expect(find.byType(TextField), findsNothing);
      await tester.pump();
      await tester.ensureVisible(find.text('Pusulamı kontrol et'));
      await tester.tap(find.text('Pusulamı kontrol et'));
      await tester.pumpAndSettle();
      expect(find.text('Karşılaştırdım · cevabı kaydet'), findsNothing);
      expect(find.text('Pusulamı kontrol et'), findsNothing);
      expect(answers, [0]);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'compass shows feedback immediately and one Continue advances exactly once',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      List<LearningEvent> saved = [];
      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(
            tasks: [
              SessionTask(id: 'first', task: quiz),
              SessionTask(id: 'second', task: quiz),
            ],
            userId: 'u',
            moduleType: 'compass',
            learningMode: LearningMode.compass,
            onCheckpoint: (events) async => saved = events,
            onComplete: (_) async => completed = true,
          ),
        ),
      );
      Future<void> tap(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      for (var i = 0; i < 2; i++) {
        await tap('A');
        await tap('Eminim');
        await tap('Pusulamı kontrol et');
        expect(find.textContaining('Kör nokta'), findsOneWidget);
        expect(find.textContaining('Doğru cevap: B'), findsOneWidget);
        expect(find.text('Devam et'), findsOneWidget);
        expect(find.text('Karşılaştırdım · cevabı kaydet'), findsNothing);
        expect(saved.length, i + 1);
        expect(saved.map((e) => e.object_id).toSet().length, i + 1);
        await tap('Devam et');
        expect(completed, i == 1);
        if (i == 0) expect(find.text('Pusulamı kontrol et'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('setup shows all six modes in a scrollable small layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: StudySetupScreen(
          subject: 'Uzun bir konu adı',
          initialPool: 'mockQuiz',
        ),
      ),
    );
    await tester.scrollUntilVisible(find.text('Karar Pusulası'), 250);
    expect(find.text('Karar Pusulası'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'recall session checkpoints once and shows self-rated feedback on small screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      List<LearningEvent> saved = [];
      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(
            tasks: [SessionTask(id: 'card', task: card)],
            userId: 'u',
            moduleType: 'recall',
            learningMode: LearningMode.recall,
            onCheckpoint: (events) async {
              saved = events;
            },
            onComplete: (_) async {
              completed = true;
            },
          ),
        ),
      );
      expect(find.byType(TextField), findsNothing);
      await tester.ensureVisible(find.text('Referans cevabı aç'));
      await tester.tap(find.text('Referans cevabı aç'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Cevabım örtüşüyor'));
      await tester.tap(find.text('Cevabım örtüşüyor'));
      await tester.pumpAndSettle();
      expect(saved.single.module_type, 'recall');
      expect(saved.single.object_id, 'card');
      expect(find.text('Hatırladım olarak işaretledin'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Devam et'));
      await tester.tap(find.text('Devam et'));
      await tester.pumpAndSettle();
      expect(completed, true);
    },
  );
}
