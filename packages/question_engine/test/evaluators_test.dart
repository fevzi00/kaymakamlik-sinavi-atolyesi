import 'package:test/test.dart';
import 'package:core/core.dart';
import 'package:question_engine/question_engine.dart';

void main() {
  group('Evaluators', () {
    test('SingleChoiceEvaluator', () {
      final task = Task.singleChoice(prompt: 'A', options: ['A', 'B'], correct_index: 0);
      final eval = SingleChoiceEvaluator();
      expect(eval.evaluate(task as TaskSingleChoice, 0), 1.0);
      expect(eval.evaluate(task, 1), 0.0);
    });

    test('TrueFalseEvaluator', () {
      final task = Task.trueFalse(statement: 'A', is_true: true);
      final eval = TrueFalseEvaluator();
      expect(eval.evaluate(task as TaskTrueFalse, true), 1.0);
      expect(eval.evaluate(task, false), 0.0);
    });

    test('FillBlankEvaluator', () {
      final task = Task.fillBlank(text: 'Vali ilin _ idaresinden sorumludur', blank_word: 'genel');
      final eval = FillBlankEvaluator();
      
      expect(eval.evaluate(task as TaskFillBlank, 'genel'), 1.0);
      expect(eval.evaluate(task, 'GENEL'), 1.0);
      expect(eval.evaluate(task, 'gEnel '), 1.0);
      expect(eval.evaluate(task, 'yanlis'), 0.0);
    });
  });
}
