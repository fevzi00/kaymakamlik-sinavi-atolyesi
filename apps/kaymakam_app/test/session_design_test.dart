import 'dart:async';

import 'package:core/core.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';
import 'package:kaymakam_app/features/session/session_result_screen.dart';
import 'package:kaymakam_app/features/session/task_reference.dart';
import 'package:kaymakam_app/theme/app_theme.dart';

void main() {
  final tasks = [
    SessionTask(
      id: 'first',
      task: const Task.singleChoice(
        prompt: 'İlk soru',
        options: ['Birinci seçenek', 'İkinci seçenek'],
        correct_index: 0,
      ),
      explanation: List.filled(30, 'Ayrıntılı referans açıklaması.').join(' '),
    ),
    SessionTask(
      id: 'second',
      task: const Task.trueFalse(statement: 'İkinci soru', is_true: false),
    ),
  ];
  LearningEvent event(String id, bool correct) => LearningEvent(
    id: 'event-$id',
    user_id: 'test',
    object_id: id,
    module_type: 'quiz',
    created_at: DateTime(2026, 10, 9),
    duration_ms: 2000,
    is_correct: correct,
    score: correct ? 1 : 0,
  );

  test('references do not repeat shared true-false explanations', () {
    expect(
      taskReference(
        SessionTask(
          id: 'tf',
          task: const Task.trueFalse(
            statement: 'Önerme',
            is_true: true,
            explanation: 'Aynı açıklama',
          ),
          explanation: 'Aynı açıklama',
          topic: 'Konu metaverisi',
          subtopic: 'Paket 01',
        ),
      ),
      'Doğru\n\nAynı açıklama',
    );
  });

  testWidgets(
    'long feedback keeps action visible at 150 percent text and retries failed saves',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var saves = 0;
      var completed = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: SessionScreen(
            tasks: [tasks.first],
            userId: 'test',
            moduleType: 'quiz',
            learningMode: LearningMode.quiz,
            onCheckpoint: (events) async {
              saves++;
              expect(events.length, 1);
              if (saves == 1) throw StateError('disk failure');
            },
            onComplete: (_) async => completed++,
          ),
        ),
      );
      await tester.ensureVisible(find.text('İkinci seçenek'));
      await tester.tap(find.text('İkinci seçenek'));
      await tester.pumpAndSettle();
      expect(find.text('Devam et').hitTestable(), findsOneWidget);
      expect(find.text('Seçtiğin cevap · tekrar incele'), findsOneWidget);
      expect(completed, 0);
      await tester.tap(find.text('Devam et'));
      await tester.pumpAndSettle();
      expect(saves, 2);
      expect(completed, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'double continue cannot skip the next question or duplicate completion',
    (tester) async {
      var completed = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(
            tasks: tasks,
            userId: 'test',
            moduleType: 'quiz',
            onComplete: (events) async {
              completed++;
              expect(events.map((e) => e.object_id), ['first', 'second']);
            },
          ),
        ),
      );
      await tester.tap(find.text('Birinci seçenek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam et'));
      await tester.tap(find.text('Devam et'));
      await tester.pumpAndSettle();
      expect(find.text('İkinci soru'), findsOneWidget);
      expect(completed, 0);
      await tester.tap(find.text('Yanlış'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam et'));
      await tester.tap(find.text('Devam et'));
      await tester.pumpAndSettle();
      expect(completed, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('saving state disables continue until checkpoint finishes', (
    tester,
  ) async {
    final pending = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: SessionScreen(
          tasks: [tasks.first],
          userId: 'test',
          moduleType: 'quiz',
          onCheckpoint: (_) => pending.future,
          onComplete: (_) async {},
        ),
      ),
    );
    await tester.tap(find.text('Birinci seçenek'));
    await tester.pump();
    expect(find.text('Kaydediliyor…'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Devam et'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'result notebook filters answers and opens references in ${dark ? "dark" : "light"}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
            home: SessionResultScreen(
              tasks: tasks,
              events: [event('first', true), event('second', false)],
              learningMode: LearningMode.quiz,
            ),
          ),
        );
        await tester.scrollUntilVisible(find.text('İkinci soru'), 200);
        expect(find.text('İlk soru'), findsNothing);
        await tester.tap(find.text('İkinci soru'));
        await tester.pumpAndSettle();
        expect(find.text('Yanlış'), findsOneWidget);
        await tester.ensureVisible(find.text('Tüm cevaplar (2)'));
        await tester.tap(find.text('Tüm cevaplar (2)'));
        await tester.pumpAndSettle();
        expect(find.text('İlk soru'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('empty and self-rated results do not imply exam success', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SessionResultScreen(
          events: const [],
          learningMode: LearningMode.recall,
        ),
      ),
    );
    expect(find.text('—'), findsOneWidget);
    expect(
      find.textContaining('otomatik bilgi ölçümü değildir'),
      findsOneWidget,
    );
    expect(find.text('Cevapların ve ilerlemen kaydedildi.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
