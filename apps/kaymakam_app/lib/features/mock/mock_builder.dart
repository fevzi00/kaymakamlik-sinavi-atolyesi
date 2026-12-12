import 'dart:math';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:learning_engine/learning_engine.dart';

export 'package:exam_engine/mock_scoring.dart';

/// Fixed subject quotas, evenly rotating topics; not an official exam paper.
Future<List<SessionTask>> buildMock(
  ExamDatabase db,
  MockBlueprint blueprint, {
  Random? random,
}) async {
  final rng = random ?? Random();
  final result = <SessionTask>[];
  for (final subject in blueprint.subjects) {
    final pool = await SessionBuilder(db).buildSession(
      type: SessionType.mockQuiz,
      subjectId: subject.title,
      learningMode: LearningMode.quiz,
      limit: 100000,
    );
    final unique = {
      for (final task in pool)
        if (task.task is TaskSingleChoice &&
            (task.authoredMode == null || task.authoredMode == 'quiz'))
          task.id: task,
    };
    if (unique.length < subject.questions) {
      throw StateError(
        '${subject.title}: ${subject.questions} soru gerekli, '
        '${unique.length} kullanılabilir soru var.',
      );
    }
    final topics = <String, List<SessionTask>>{};
    for (final task in unique.values) {
      topics.putIfAbsent(task.topic ?? 'Genel', () => []).add(task);
    }
    final buckets = topics.values.toList()..shuffle(rng);
    for (final bucket in buckets) {
      bucket.shuffle(rng);
    }
    var added = 0;
    while (added < subject.questions) {
      for (final bucket in buckets) {
        if (bucket.isEmpty) continue;
        result.add(bucket.removeLast());
        added++;
        if (added == subject.questions) break;
      }
    }
  }
  if (result.map((t) => t.id).toSet().length != blueprint.total) {
    throw StateError('Deneme dağılımında tekrar eden soru var.');
  }
  return result;
}
