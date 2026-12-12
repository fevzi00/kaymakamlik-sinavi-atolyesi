import 'package:core/core.dart';
import 'package:learning_engine/learning_engine.dart';

/// Learning format is independent from the pool (new, due, mistakes, saved).
enum LearningMode {
  quiz('Çoktan seçmeli', 'Seçenekleri değerlendir, cevabını kontrol et.'),
  trueFalse('Doğru / yanlış', 'Önermeleri sınayarak ayrımları öğren.'),
  fillBlank('Boşluk doldurma', 'Eksik kavramı seçeneklerden seç.'),
  flashcard('Bilgi kartları', 'Düşün, kartı çevir, kendini değerlendir.'),
  recall('Önce Hatırla', 'Zihninde hatırla, cevabı aç ve karşılaştır.'),
  compass('Karar Pusulası', 'Karar ver, eminliğini tart, sonucu karşılaştır.'),
  comparison('İki Yargı', 'İki yakın yargıyı karşılaştır, doğru olanı seç.');

  const LearningMode(this.title, this.description);
  final String title, description;

  bool accepts(Task task) => switch (this) {
    LearningMode.quiz || LearningMode.compass => task is TaskSingleChoice,
    LearningMode.comparison =>
      task is TaskSingleChoice && task.options.length == 2,
    LearningMode.trueFalse => task is TaskTrueFalse,
    LearningMode.fillBlank => task is TaskFillBlank,
    LearningMode.flashcard => task is TaskFlashcard,
    LearningMode.recall => task is TaskFlashcard || task is TaskFillBlank,
  };
}

/// Published authored modes are strict; old unlabelled demo content keeps its behavior.
bool acceptsLearningMode(SessionTask entry, LearningMode mode) =>
    mode.accepts(entry.task) &&
    (entry.authoredMode == null || entry.authoredMode == mode.name);

const kaymakamLearningModes = [
  LearningMode.quiz,
  LearningMode.trueFalse,
  LearningMode.fillBlank,
  LearningMode.flashcard,
  LearningMode.recall,
  LearningMode.compass,
];
const splLearningModes = [
  LearningMode.quiz,
  LearningMode.trueFalse,
  LearningMode.fillBlank,
  LearningMode.flashcard,
  LearningMode.recall,
  LearningMode.comparison,
];
