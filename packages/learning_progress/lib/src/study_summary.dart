import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

import 'study_goal.dart';

class StudyDay {
  final DateTime date;
  final int answers;
  const StudyDay(this.date, this.answers);
}

class SubjectSummary {
  final String name;
  final int total, studied, mistakes, due;
  const SubjectSummary(
    this.name,
    this.total,
    this.studied,
    this.mistakes,
    this.due,
  );
  double get coverage => total == 0 ? 0 : studied / total;
}

class StudySummary {
  final int todayAnswers, todayCorrect;
  final List<SubjectSummary> subjects;
  final int dailyGoal;
  final int streak;
  final List<StudyDay> week;
  final int selfRatedAnswers;
  final bool dailyMosaicCompleted;
  final int dailyMosaicStreak;
  final Set<String> dailyMosaicDays;
  const StudySummary(
    this.todayAnswers,
    this.todayCorrect,
    this.subjects, {
    this.dailyGoal = 20,
    this.streak = 0,
    this.week = const [],
    this.selfRatedAnswers = 0,
    this.dailyMosaicCompleted = false,
    this.dailyMosaicStreak = 0,
    this.dailyMosaicDays = const {},
  });
  int get weeklyAnswers => week.fold(0, (sum, day) => sum + day.answers);
  int get activeDays => week.where((day) => day.answers > 0).length;
  int get mistakes => subjects.fold(0, (sum, s) => sum + s.mistakes);
  int get due => subjects.fold(0, (sum, s) => sum + s.due);
  int get total => subjects.fold(0, (sum, s) => sum + s.total);
}

class StudySummaryRepository {
  final ExamDatabase db;
  StudySummaryRepository(this.db);

  Stream<StudySummary> watch(String userId) => Stream<void>.multi((controller) {
    final subscription = db.tableUpdates().listen(
      (_) => controller.add(null),
      onError: controller.addError,
    );
    controller.add(null);
    controller.onCancel = subscription.cancel;
  }).asyncMap((_) => load(userId));

  Future<StudySummary> load(
    String userId, {
    DateTime? at,
  }) => db.transaction(() async {
    final now = (at ?? DateTime.now()).toLocal();
    final midnight = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final weekStart = DateTime(now.year, now.month, now.day - 6);
    final dailyGoal = await StudyGoalRepository(db).load(userId);
    String dayKey(DateTime date) =>
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final dailyRows = await db
        .customSelect(
          "SELECT entry_key FROM local_study_entries WHERE user_id = ? AND entry_key LIKE 'daily_mosaic:%'",
          variables: [Variable(userId)],
        )
        .get();
    final dailyDays = dailyRows
        .map((r) => r.read<String>('entry_key').split(':').last)
        .toSet();
    final dailyDone = dailyDays.contains(dayKey(midnight));
    var dailyDay = dailyDone
        ? midnight
        : DateTime(now.year, now.month, now.day - 1);
    var dailyStreak = 0;
    while (dailyDays.contains(dayKey(dailyDay))) {
      dailyStreak++;
      dailyDay = DateTime(dailyDay.year, dailyDay.month, dailyDay.day - 1);
    }
    final objects = await db.select(db.contentObjects).get();
    final states = {
      for (final s in await db.select(db.userItemStates).get())
        if (s.userId == userId) s.objectId: s,
    };
    final history = (await db.select(db.outboxEvents).get())
        .where((e) => e.userId == userId && !e.createdAt.isAfter(now))
        .toList();
    final activeDates = {
      for (final e in history)
        DateTime(
          e.createdAt.toLocal().year,
          e.createdAt.toLocal().month,
          e.createdAt.toLocal().day,
        ),
    };
    var day = midnight;
    if (!activeDates.contains(day))
      day = DateTime(now.year, now.month, now.day - 1);
    var streak = 0;
    while (activeDates.contains(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    final weeklyEvents = history
        .where(
          (e) =>
              e.userId == userId &&
              !e.createdAt.isBefore(weekStart) &&
              !e.createdAt.isAfter(now),
        )
        .toList();
    final events = weeklyEvents.where(
      (e) =>
          e.userId == userId &&
          !e.createdAt.isBefore(midnight) &&
          e.createdAt.isBefore(tomorrow),
    );
    final groups = <String, List<ContentObject>>{};
    for (final object in objects.where((o) => o.objectType == 'task')) {
      try {
        final payload = jsonDecode(object.payload) as Map<String, dynamic>;
        if (!isPlayableContentPayload(payload)) continue;
        final subject =
            (payload['subject_id'] ?? payload['subject']) as String?;
        if (subject != null && subject.isNotEmpty) {
          groups.putIfAbsent(subject, () => []).add(object);
        }
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    final names = groups.keys.toList()..sort();
    return StudySummary(
      events.length,
      events.where((e) => e.isCorrect).length,
      [
        for (final name in names)
          SubjectSummary(
            name,
            groups[name]!.length,
            groups[name]!.where((o) => states.containsKey(o.id)).length,
            groups[name]!
                .where((o) => states[o.id]?.consecutiveCorrects == 0)
                .length,
            groups[name]!
                .where(
                  (o) =>
                      states[o.id]?.nextReviewAt != null &&
                      !states[o.id]!.nextReviewAt!.isAfter(now),
                )
                .length,
          ),
      ],
      dailyGoal: dailyGoal,
      dailyMosaicCompleted: dailyDone,
      dailyMosaicStreak: dailyStreak,
      dailyMosaicDays: dailyDays,
      streak: streak,
      week: [
        for (var i = 0; i < 7; i++)
          StudyDay(
            DateTime(now.year, now.month, now.day - 6 + i),
            weeklyEvents.where((e) {
              final date = e.createdAt.toLocal();
              final day = DateTime(now.year, now.month, now.day - 6 + i);
              return date.year == day.year &&
                  date.month == day.month &&
                  date.day == day.day;
            }).length,
          ),
      ],
      selfRatedAnswers: weeklyEvents
          .where((e) => e.moduleType == 'recall' || e.moduleType == 'flashcard')
          .length,
    );
  });
}
