import 'package:test/test.dart';
import 'package:core/core.dart';
import 'package:question_engine/question_engine.dart';
import 'package:learning_engine/learning_engine.dart';

void main() {
  test('ModuleSession cycle', () {
    final tasks = [
      SessionTask(
        id: 't1',
        task: const Task.singleChoice(prompt: 'A', options: ['1', '2'], correct_index: 0),
      ),
      SessionTask(
        id: 't2',
        task: const Task.trueFalse(statement: 'B', is_true: true),
      ),
    ];

    bool completedCalled = false;
    List<LearningEvent> resultingEvents = [];

    final session = ModuleSession(
      userId: 'u1',
      moduleType: 'mock',
      tasks: tasks,
      onComplete: (events) {
        completedCalled = true;
        resultingEvents = events;
      },
    );

    expect(session.state.isCompleted, false);
    expect(session.state.currentIndex, 0);

    // Answer first task correctly
    session.answerTask(0, SingleChoiceEvaluator());
    
    expect(session.state.currentIndex, 1);
    expect(session.state.isCompleted, false);
    expect(session.state.events.length, 1);
    expect(session.state.events.first.is_correct, true);
    expect(session.state.events.first.object_id, 't1');

    // Answer second task incorrectly
    session.answerTask(false, TrueFalseEvaluator());
    
    expect(session.state.isCompleted, true);
    expect(session.state.events.length, 2);
    expect(session.state.events.last.is_correct, false);
    expect(session.state.events.last.object_id, 't2');
    
    expect(completedCalled, true);
    expect(resultingEvents.length, 2);
  });
}
