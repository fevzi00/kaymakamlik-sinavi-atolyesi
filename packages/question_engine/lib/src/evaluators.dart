import 'package:core/core.dart';
import 'text_normalizer.dart';

abstract class Evaluator<TTask extends Task, TAnswer> {
  double evaluate(TTask task, TAnswer answer);
}

class SingleChoiceEvaluator implements Evaluator<TaskSingleChoice, int> {
  @override
  double evaluate(TaskSingleChoice task, int answer) {
    return task.correct_index == answer ? 1.0 : 0.0;
  }
}

class TrueFalseEvaluator implements Evaluator<TaskTrueFalse, bool> {
  @override
  double evaluate(TaskTrueFalse task, bool answer) {
    return task.is_true == answer ? 1.0 : 0.0;
  }
}

class MatchingEvaluator implements Evaluator<TaskMatching, Map<String, String>> {
  @override
  double evaluate(TaskMatching task, Map<String, String> answer) {
    if (task.pairs.isEmpty) return 1.0;
    
    int correctCount = 0;
    answer.forEach((key, value) {
      if (task.pairs[key] == value) {
        correctCount++;
      }
    });
    
    return correctCount / task.pairs.length;
  }
}

class FlashcardEvaluator implements Evaluator<TaskFlashcard, int> {
  // Flashcard is self-evaluated. Answer is 0 (again), 1 (hard), 2 (good), 3 (easy)
  @override
  double evaluate(TaskFlashcard task, int answer) {
    if (answer == 0) return 0.0;
    if (answer == 1) return 0.33;
    if (answer == 2) return 0.66;
    return 1.0;
  }
}

class FillBlankEvaluator implements Evaluator<TaskFillBlank, String> {
  @override
  double evaluate(TaskFillBlank task, String answer) {
    const matcher = TextMatcher();
    final accepted = [task.blank_word, ...task.aliases];
    final result = matcher.match(answer, accepted, allowTypo: true);
    return result.isCorrect ? 1.0 : 0.0;
  }
}
