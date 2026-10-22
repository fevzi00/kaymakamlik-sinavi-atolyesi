import 'dart:convert';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kaymakam_app/features/workshop/workshop_screen.dart';
import 'package:kaymakam_app/features/workshop/workshop_store.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/session/session_screen.dart';
import 'package:kaymakam_app/features/session/study_setup_screen.dart';
import 'package:kaymakam_app/features/subject/subject_list_screen.dart';
import 'package:kaymakam_app/features/mock/mock_catalog_screen.dart';
import 'package:kaymakam_app/theme/app_theme.dart';
import 'package:kaymakam_app/theme/theme_controller.dart';

void main() {
  late ExamDatabase db;
  setUp(() async {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
    for (var level = 1; level <= 3; level++) {
      final payloads = <String, Map<String, dynamic>>{
        'single_choice': {
          'prompt': 'Seçim $level',
          'options': ['A$level', 'B$level'],
          'correctOptionIndex': 0,
        },
        'true_false': {'statement': 'Önerme $level', 'is_true': false},
        'flashcard': {'front': 'Kart $level', 'back': 'Kart cevabı $level'},
        'fill_blank': {
          'text': 'Eksik ___',
          'blanks': ['Yanıt$level'],
          'options': ['Yanıt$level', 'Diğer$level'],
        },
      };
      for (final entry in payloads.entries) {
        for (var copy = 0; copy < 8; copy++) {
          await db
              .into(db.contentObjects)
              .insert(
                ContentObject(
                  id: '${entry.key}$level-$copy',
                  objectType: 'task',
                  kind: entry.key,
                  payload: jsonEncode({
                    ...entry.value,
                    'subject': 'Test konusu',
                    'difficulty': level,
                  }),
                  versionTag: 'test',
                ),
              );
        }
      }
    }
  });
  tearDown(() => db.close());

  test(
    '20 distinct workshop questions strictly use chosen difficulty and quotas',
    () async {
      final pool = await SessionBuilder(db)
          .buildSession(type: SessionType.mockQuiz, limit: 1000);
      for (final level in WorkshopLevel.values) {
        final tasks = buildWorkshop(pool, level);
        expect(tasks.length, 20);
        expect(tasks.map((t) => t.id).toSet(), hasLength(20));
        expect(
          tasks.map((t) => t.presentationMode),
          unorderedEquals(workshopOrder.map((m) => m.name)),
        );
        expect(tasks.every((t) => t.difficulty == level.value), true);
        expect(tasks.any((t) => t.task is TaskFlashcard), false);
      }
      expect(
        () => buildWorkshop(
          pool.where((t) => t.task is! TaskTrueFalse).toList(),
          WorkshopLevel.easy,
        ),
        throwsStateError,
      );
      expect(contentDifficulty('medium'), 2);
      expect(contentDifficulty(null), isNull);
    },
  );

  test(
    'blank choices deduplicate aliases and do not invent missing distractors',
    () {
      const task = TaskFillBlank(
        text: '___',
        blank_word: 'Ankara',
        aliases: ['Başkent'],
      );
      expect(
        blankChoices(task, {
          'options': ['ankara', 'Başkent', ' İzmir ', 'İzmir'],
        }),
        unorderedEquals(['Ankara', 'İzmir']),
      );
      expect(
        blankChoices(task, {
          'options': ['Ankara', 'Başkent'],
        }),
        isEmpty,
      );
    },
  );

  test(
    'blank catalog excludes questions without options but recall retains them',
    () async {
      await db
          .into(db.contentObjects)
          .insert(
            const ContentObject(
              id: 'missing',
              objectType: 'task',
              kind: 'fill_blank',
              payload:
                  '{"subject":"Eksik konu","text":"___","blanks":["Yanıt"]}',
              versionTag: 'test',
            ),
          );
      final counts = await SessionBuilder(db)
          .countBySubject(type: SessionType.mockQuiz, userId: 'u');
      expect(counts['Eksik konu']?[LearningMode.fillBlank], isNull);
      expect(counts['Eksik konu']?[LearningMode.recall], 1);
      expect(
        await SessionBuilder(db).buildSession(
          type: SessionType.mockQuiz,
          subjectId: 'Eksik konu',
          learningMode: LearningMode.fillBlank,
        ),
        isEmpty,
      );
    },
  );

  List<LearningEvent> events(String id, String user, DateTime date) => [
    for (var i = 0; i < workshopOrder.length; i++)
      LearningEvent(
        id: '$id-$i',
        user_id: user,
        object_id: 'q$i',
        module_type: workshopOrder[i].name,
        created_at: date,
        duration_ms: 1,
        is_correct: true,
        score: 1,
      ),
  ];

  test('points are completion based, idempotent, chronological and isolated by user', () async {
    final first = events('first', 'a', DateTime(2026, 1, 1));
    final second = events('second', 'a', DateTime(2026, 2, 1));
    final store = WorkshopStore(db, 'a');
    await store.save('Konu', WorkshopLevel.easy, first);
    await store.save('Konu', WorkshopLevel.easy, first);
    await store.save('Konu', WorkshopLevel.hard, second);
    final history = await WorkshopStore(db, 'a').history();
    expect(history.map((r) => r.points), [600, 200]);
    expect(await WorkshopStore(db, 'b').history(), isEmpty);
    expect(
      () => store.save('Konu', WorkshopLevel.easy, first.take(5).toList()),
      throwsArgumentError,
    );
    expect(
      () => WorkshopStore(db, 'b').save('Konu', WorkshopLevel.easy, first),
      throwsArgumentError,
    );
    final selfRatingsChanged = first
        .map(
          (e) =>
              isSelfRatedEvent(e) ? e.copyWith(is_correct: false, score: 0) : e,
        )
        .toList();
    expect(workshopPoints(selfRatingsChanged, WorkshopLevel.easy), 200);
  });

  test(
    'third theme cycles and persists across controller recreation',
    () async {
      SharedPreferences.setMockInitialValues({'appearance.theme.v1': 'light'});
      final theme = ThemeController();
      await theme.load();
      await theme.toggle(Brightness.light);
      expect(theme.mode, ThemeMode.dark);
      await theme.toggle(Brightness.dark);
      expect(theme.vibrant, true);
      final restored = ThemeController();
      await restored.load();
      expect(restored.vibrant, true);
      expect(restored.mode, ThemeMode.light);
      await restored.toggle(Brightness.light);
      expect(restored.vibrant, false);
      expect(restored.mode, ThemeMode.light);
      theme.dispose();
      restored.dispose();
    },
  );

  test(
    'mock blueprints exclude Turkish and preserve historical subject quotas',
    () {
      expect(kaymakamMockBlueprints.map((b) => b.total), [22, 38, 28, 12]);
      expect(
        kaymakamMockBlueprints
            .expand((b) => b.subjects)
            .map((s) => s.questions)
            .reduce((a, b) => a + b),
        100,
      );
      expect(
        kaymakamMockBlueprints.every((b) => !b.distributionApproved),
        true,
      );
      expect(
        kaymakamMockBlueprints
            .expand((b) => b.subjects)
            .any((s) => s.id == 'turkish'),
        false,
      );
    },
  );

  testWidgets('mode to topic starts immediately without a second mode picker', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SubjectListScreen(
          db: db,
          syncService: SyncService(db),
          initialMode: LearningMode.fillBlank,
          fixedMode: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('subject-mode')), findsNothing);
    await tester.ensureVisible(find.text('Test konusu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test konusu'));
    await tester.pumpAndSettle();
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(find.byType(StudySetupScreen), findsNothing);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final daily in [false, true]) {
    testWidgets(
      '20 mixed questions complete and open separate history daily=$daily',
      (tester) async {
        final runtime = MembershipRuntime(
          gateway: const UnavailablePurchaseGateway(),
          demoLimitsEnabled: daily,
        );
        addTearDown(runtime.dispose);
        await tester.pumpWidget(
          MembershipScope(
            runtime: runtime,
            child: MaterialApp(
              theme: AppTheme.vibrantTheme,
              home: WorkshopLevelScreen(
                db: db,
                subject: 'Test konusu',
                user: 'local_user',
                daily: daily,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tap(String label) async {
          if (find.text(label).evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              find.text(label),
              200,
              scrollable: find.byType(Scrollable).first,
            );
          }
          await tester.ensureVisible(find.text(label).last);
          await tester.pumpAndSettle();
          await tester.tap(find.text(label).last);
          await tester.pumpAndSettle();
        }

        if (!daily) await tap('01 · Temel');
        final tasks = tester
            .widget<SessionScreen>(find.byType(SessionScreen))
            .tasks;
        for (var i = 0; i < 20; i++) {
          final task = tasks[i].task;
          expect(find.byType(TextField), findsNothing);
          if (tasks[i].presentationMode == 'compass') {
            await tap((task as TaskSingleChoice).options[task.correct_index]);
            await tap('Eminim');
            await tap('Pusulamı kontrol et');
            expect(find.text('Karşılaştırdım · cevabı kaydet'), findsNothing);
            expect(find.text('Devam et'), findsOneWidget);
          } else if (task is TaskTrueFalse) {
            await tap(task.is_true ? 'Doğru' : 'Yanlış');
          } else if (task is TaskFillBlank) {
            await tap(task.blank_word);
          } else {
            await tap((task as TaskSingleChoice).options[task.correct_index]);
          }
          await tap('Devam et');
        }
        expect(find.text('Kişisel öğrenme puanın'), findsOneWidget);
        expect(
          (await WorkshopStore(db, 'local_user').history(daily: daily))
              .single
              .points,
          200,
        );
        if (daily) {
          expect(find.text('Günlük görev tamamlandı!'), findsOneWidget);
        }
        await tap('Puan geçmişim');
        expect(find.byType(DataTable), findsNothing);
        expect(find.text('+200 puan'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  testWidgets('mock catalog offers runnable section exams', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.vibrantTheme,
        home: MockCatalogScreen(db: db),
      ),
    );
    expect(
      find.text('Atatürk İlkeleri ve İnkılap Tarihi · 8 soru'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, '22 soruluk denemeyi başlat'),
          )
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });
}
