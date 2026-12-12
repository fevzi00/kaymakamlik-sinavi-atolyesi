import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:learning_progress/learning_progress.dart';

import '../../core/study_data_builder.dart';
import '../../core/study_session_store.dart';
import 'session_screen.dart';
import 'session_result_screen.dart';
import 'study_setup_screen.dart';
import '../membership/study_access.dart';
import '../../core/demo_catalog.dart';

const studyModes = {
  'learnNew': 'Yeni sorular',
  'mockQuiz': 'Karışık çalışma',
  'mistakes': 'Yanlışlarım',
  'review': 'Zamanı gelen tekrarlar',
  'bookmarks': 'İşaretli sorular',
};

Future<void> openSavedStudy(
  BuildContext context,
  ExamDatabase db,
  SavedStudySession saved,
  String userId,
) async {
  final demoIds = await allowedStudyIds(context, db);
  if (!context.mounted) return;
  final demoEligible =
      demoIds != null && saved.tasks.every((task) => demoIds.contains(task.id));
  if (demoIds != null &&
      !demoEligible &&
      !await requireFullStudyAccess(context, 'Bu çalışma')) {
    return;
  }
  if (!context.mounted) return;
  final store = StudySessionStore(db, userId);
  final bookmarks = await store.bookmarks();
  if (!context.mounted || currentLearnerId() != userId) return;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (routeContext) => SessionScreen(
        tasks: saved.tasks,
        demoEligible: demoEligible,
        initialEvents: saved.events,
        userId: userId,
        moduleType: saved.learningMode?.name ?? saved.mode,
        learningMode: saved.learningMode,
        subject: saved.subject,
        bookmarkedIds: bookmarks,
        onBookmark: (id, selected) async {
          if (currentLearnerId() != userId) throw StateError('Account changed');
          await store.setBookmark(id, selected);
        },
        onCheckpoint: (events) async {
          if (currentLearnerId() != userId) throw StateError('Account changed');
          await db.transaction(() async {
            await ProgressRepository(db).processEvents(events);
          });
        },
        onComplete: (events) async {
          if (currentLearnerId() != userId) throw StateError('Account changed');
          await db.transaction(() async {
            await ProgressRepository(db).processEvents(events);
            await store.clear();
          });
          if (routeContext.mounted) {
            Navigator.of(routeContext).pushReplacement(
              MaterialPageRoute(
                builder: (_) => SessionResultScreen(
                  events: events,
                  subject: saved.subject,
                  learningMode: saved.learningMode,
                  tasks: saved.tasks,
                ),
              ),
            );
          }
        },
      ),
    ),
  );
}

Future<void> chooseStudy(
  BuildContext context,
  ExamDatabase db,
  String subject,
  SessionType defaultMode, {
  Set<String>? selectedIds,
  LearningMode initialMode = LearningMode.quiz,
  bool direct = false,
}) async {
  final user = currentLearnerId();
  if (selectedIds == null &&
      !demoSubjects.contains(subject) &&
      !hasFullStudyAccess(context)) {
    if (!await requireFullStudyAccess(context, subject)) return;
    if (!context.mounted) return;
  }
  final demoIds = await allowedStudyIds(context, db);
  if (!context.mounted || currentLearnerId() != user) return;
  final selection = demoIds == null
      ? selectedIds
      : selectedIds == null
      ? demoIds
      : demoIds.intersection(selectedIds);
  Future<Set<String>?> allowed(String pool) async {
    if (pool != 'bookmarks') return selection;
    final marks = await StudySessionStore(db, user).bookmarks();
    return selection == null ? marks : marks.intersection(selection);
  }

  final choice = direct
      ? StudyChoice(defaultMode.name, initialMode, 10)
      : await Navigator.of(context).push<StudyChoice>(
          MaterialPageRoute(
            builder: (_) => StudySetupScreen(
              subject: subject,
              initialPool: defaultMode.name,
              initialMode: initialMode,
              allowPoolSelection: selectedIds == null,
              loadAvailability: (pool) async {
                if (currentLearnerId() != user) {
                  throw StateError('Account changed');
                }
                final tasks = await SessionBuilder(db).buildSession(
                  type: pool == 'bookmarks'
                      ? SessionType.mockQuiz
                      : SessionType.values.byName(pool),
                  subjectId: selectedIds == null ? subject : null,
                  userId: user,
                  limit: 2147483647,
                  allowedIds: await allowed(pool),
                );
                if (currentLearnerId() != user) {
                  throw StateError('Account changed');
                }
                return {
                  for (final mode in kaymakamLearningModes)
                    mode: tasks
                        .where(
                          (t) =>
                              acceptsLearningMode(t, mode) &&
                              (mode != LearningMode.fillBlank ||
                                  t.blankOptions.length >= 2),
                        )
                        .length,
                };
              },
            ),
          ),
        );
  if (choice == null || !context.mounted) return;
  final mode = choice.pool;
  try {
    final tasks = await SessionBuilder(db).buildSession(
      type: mode == 'bookmarks'
          ? SessionType.mockQuiz
          : SessionType.values.byName(mode),
      userId: user,
      subjectId: selectedIds == null ? subject : null,
      limit: choice.count,
      learningMode: choice.mode,
      allowedIds: await allowed(mode),
    );
    if (!context.mounted || currentLearnerId() != user) return;
    if (tasks.isEmpty) {
      if (demoIds != null) {
        await requireFullStudyAccess(context, 'Bu havuzdaki diğer sorular');
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$subject: ${studyModes[mode]} / ${choice.mode.title} için uyumlu soru bulunmuyor. Başka bir mod veya havuz seç.',
          ),
        ),
      );
      return;
    }
    final saved = SavedStudySession(
      subject: subject,
      mode: mode,
      tasks: tasks,
      learningMode: choice.mode,
    );
    if (context.mounted) await openSavedStudy(context, db, saved, user);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Çalışma açılamadı. Lütfen yeniden dene.'),
        ),
      );
    }
  }
}
