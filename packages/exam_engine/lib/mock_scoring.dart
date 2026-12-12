import 'package:core/core.dart';
import 'package:learning_engine/learning_engine.dart';

/// Scores single-choice answers without a wrong-answer deduction.
({int correct, int wrong, int blank}) gradeMock(
  List<SessionTask> tasks,
  List<int?> answers,
) {
  if (tasks.length != answers.length) {
    throw ArgumentError('Cevap sayısı uyuşmuyor');
  }
  var correct = 0, wrong = 0, blank = 0;
  for (var i = 0; i < tasks.length; i++) {
    final task = tasks[i].task as TaskSingleChoice;
    if (answers[i] == null) {
      blank++;
    } else if (answers[i]! < 0 || answers[i]! >= task.options.length) {
      throw ArgumentError('Geçersiz seçenek');
    } else if (answers[i] == task.correct_index) {
      correct++;
    } else {
      wrong++;
    }
  }
  return (correct: correct, wrong: wrong, blank: blank);
}
