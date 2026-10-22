import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/features/subject/subject_list_screen.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';
import 'package:kaymakam_app/features/session/study_setup_screen.dart';
import 'package:kaymakam_app/theme/app_theme.dart';

void main() {
  late ExamDatabase db;
  setUp(() async {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.contentObjects)
        .insert(
          const ContentObject(
            id: 'mcq',
            objectType: 'task',
            kind: 'single_choice',
            payload: '{"subject":"İdare Hukuku","prompt":"Test seçimi","options":["A","B"],"correctOptionIndex":0}',
            versionTag: 'v1',
          ),
        );
    await db
        .into(db.contentObjects)
        .insert(
          const ContentObject(
            id: 'card',
            objectType: 'task',
            kind: 'flashcard',
            payload: '{"subject":"Anayasa Hukuku","front":"Test kavramı","back":"Referans"}',
            versionTag: 'v1',
          ),
        );
  });
  tearDown(() => db.close());

  test(
    'subject counts reuse mode compatibility and personal pool selection',
    () async {
      final builder = SessionBuilder(db);
      final all = await builder.countBySubject(
        type: SessionType.mockQuiz,
        userId: 'a',
      );
      expect(all['İdare Hukuku']?[LearningMode.compass], 1);
      expect(all['İdare Hukuku']?[LearningMode.recall], isNull);
      expect(all['Anayasa Hukuku']?[LearningMode.recall], 1);
      await ProgressRepository(db).processEvents([
        LearningEvent(
          id: 'answer',
          user_id: 'a',
          object_id: 'mcq',
          module_type: 'quiz',
          created_at: DateTime.now(),
          duration_ms: 1,
          is_correct: false,
          score: 0,
        ),
      ]);
      expect(
        (await builder.countBySubject(
          type: SessionType.mistakes,
          userId: 'a',
        ))['İdare Hukuku']?[LearningMode.quiz],
        1,
      );
      expect(
        await builder.countBySubject(type: SessionType.mistakes, userId: 'b'),
        isEmpty,
      );
      expect(
        (await builder.countBySubject(
          type: SessionType.learnNew,
          userId: 'a',
        )).containsKey('İdare Hukuku'),
        false,
      );
    },
  );

  test(
    'invalid correct index is excluded both from catalog and actual sessions',
    () async {
      await db
          .into(db.contentObjects)
          .insert(
            const ContentObject(
              id: 'broken',
              objectType: 'task',
              kind: 'single_choice',
              payload: '{"subject":"İdare Hukuku","prompt":"Invalid","options":["A"],"correctOptionIndex":9}',
              versionTag: 'v1',
            ),
          );
      final builder = SessionBuilder(db);
      expect(
        (await builder.countBySubject(
          type: SessionType.mockQuiz,
          userId: 'a',
        ))['İdare Hukuku']?[LearningMode.quiz],
        1,
      );
      expect(
        await builder.buildSession(
          type: SessionType.mockQuiz,
          allowedIds: {'broken'},
        ),
        isEmpty,
      );
    },
  );

  testWidgets(
    'mode and availability survive topic selection; search is Turkish-aware',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SubjectListScreen(
            db: db,
            syncService: SyncService(db),
            initialMode: LearningMode.compass,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('subject-mode')),
          matching: find.text('Karar Pusulası'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining(RegExp(r'\d+ uygun soru')), findsNothing);
      await tester.enterText(find.byType(TextField), 'İDARE');
      await tester.pump();
      expect(find.text('Anayasa Hukuku'), findsNothing);
      await tester.ensureVisible(find.text('İdare Hukuku'));
      await tester.tap(find.text('İdare Hukuku'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SessionScreen>(find.byType(SessionScreen)).learningMode,
        LearningMode.compass,
      );
      expect(find.byType(StudySetupScreen), findsNothing);
      expect(find.text('Test seçimi'), findsOneWidget);
      expect(find.text('KARAR → EMİNLİK → GERİ BİLDİRİM'), findsOneWidget);
      expect(find.text('Neden bu cevap?'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'available-only filter hides empty topics and changing mode updates counts',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SubjectListScreen(db: db, syncService: SyncService(db)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yalnızca uygun konular'));
      await tester.pump();
      expect(find.text('Anayasa Hukuku'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('subject-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Önce Hatırla').last);
      await tester.pumpAndSettle();
      expect(find.text('İdare Hukuku'), findsNothing);
      expect(find.text('Anayasa Hukuku'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('start action remains visible on a narrow setup screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: StudySetupScreen(
            subject: 'Uzun bir konu adı',
            initialPool: 'mockQuiz',
            loadAvailability: (_) async => {LearningMode.quiz: 2},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Çalışmaya başla').hitTestable(), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Çalışmaya başla').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
