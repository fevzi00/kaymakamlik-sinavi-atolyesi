import 'package:core/core.dart';
import 'package:learning_engine/learning_engine.dart';

import 'learning_mode.dart';

enum WorkshopLevel {
  easy(1, 'Temel', 'Temel kavramları tanı ve pekiştir.'),
  medium(2, 'Gelişen', 'Ayrımları ilişkilendir ve bilgini uygula.'),
  hard(3, 'İleri', 'İnce ayrımları ve zorlayıcı uygulamaları çalış.');

  const WorkshopLevel(this.value, this.title, this.description);
  final int value;
  final String title, description;
}

const workshopOrder = [
  ...[
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
  ],
  ...[
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
  ],
  ...[
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
  ],
  LearningMode.compass,
  LearningMode.compass,
];

List<LearningMode> workshopMissing(
  List<SessionTask> pool,
  WorkshopLevel? level, {
  List<LearningMode> order = workshopOrder,
}) => [
  for (final mode in order.toSet())
    if (pool
            .where(
              (t) =>
                  (level == null || t.difficulty == level.value) &&
                  acceptsLearningMode(t, mode) &&
                  (mode != LearningMode.fillBlank ||
                      t.blankOptions.length >= 2),
            )
            .map((t) => t.id)
            .toSet()
            .length <
        order.where((m) => m == mode).length)
      mode,
];

/// Content difficulty is authored, never inferred from question length or score.
/// Re-visiting one concept in another format is allowed, with a distinct event.
List<SessionTask> buildWorkshop(
  List<SessionTask> pool,
  WorkshopLevel? level, {
  List<LearningMode> order = workshopOrder,
}) {
  if (order.length != 20) throw ArgumentError("20 etkinlik gerekli");
  if (workshopMissing(pool, level, order: order).isNotEmpty) {
    throw StateError(
      'Bu seçimde 6 çoktan seçmeli, 6 doğru/yanlış, 6 boşluk doldurma ve 2 ${order.last.title} sorusu gerekiyor.',
    );
  }
  final used = <String>{};
  final result = [
    for (final mode in order)
      (() {
        final candidates =
            pool
                .where(
                  (t) =>
                      (level == null || t.difficulty == level.value) &&
                      acceptsLearningMode(t, mode) &&
                      (mode != LearningMode.fillBlank ||
                          t.blankOptions.length >= 2),
                )
                .toList()
              ..shuffle();
        final source = candidates.firstWhere(
          (t) => !used.contains(t.id),
          orElse: () => throw StateError('20 farklı soru gerekiyor.'),
        );
        used.add(source.id);
        return SessionTask(
          id: source.id,
          task: source.task,
          explanation: source.explanation,
          blankOptions: source.blankOptions,
          difficulty: source.difficulty,
          presentationMode: mode.name,
          authoredMode: source.authoredMode,
          topic: source.topic,
          subtopic: source.subtopic,
          sourceTitle: source.sourceTitle,
          sourceLocation: source.sourceLocation,
          sourceReference: source.sourceReference,
        );
      })(),
  ];
  result.shuffle();
  return result;
}

bool isSelfRatedEvent(LearningEvent event) =>
    ['flashcard', 'recall'].contains(event.module_type);

/// Motivation, not ranking or a knowledge test: effort + objective correct answers.
int workshopPoints(List<LearningEvent> events, WorkshopLevel level) =>
    (events.length * 5 +
        events.where((e) => !isSelfRatedEvent(e) && e.is_correct).length * 5) *
    level.value;

const splWorkshopOrder = [
  ...[
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
    LearningMode.quiz,
  ],
  ...[
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
    LearningMode.trueFalse,
  ],
  ...[
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
    LearningMode.fillBlank,
  ],
  LearningMode.comparison,
  LearningMode.comparison,
];
