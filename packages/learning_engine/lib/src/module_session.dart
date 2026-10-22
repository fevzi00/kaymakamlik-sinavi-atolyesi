import 'package:core/core.dart';
import 'package:question_engine/question_engine.dart';
import 'package:uuid/uuid.dart';

class SessionTask {
  final String id;
  final Task task;
  final String? explanation;
  final List<String> blankOptions;
  final int? difficulty;
  final String? presentationMode;
  final String? authoredMode,
      topic,
      subtopic,
      sourceTitle,
      sourceLocation,
      sourceReference;

  SessionTask({
    required this.id,
    required this.task,
    this.explanation,
    this.blankOptions = const [],
    this.difficulty,
    this.presentationMode,
    this.authoredMode,
    this.topic,
    this.subtopic,
    this.sourceTitle,
    this.sourceLocation,
    this.sourceReference,
  });
}

class SessionState {
  final List<SessionTask> tasks;
  final int currentIndex;
  final bool isCompleted;
  final List<LearningEvent> events;

  SessionState({
    required this.tasks,
    required this.currentIndex,
    required this.isCompleted,
    required this.events,
  });

  SessionState copyWith({
    List<SessionTask>? tasks,
    int? currentIndex,
    bool? isCompleted,
    List<LearningEvent>? events,
  }) {
    return SessionState(
      tasks: tasks ?? this.tasks,
      currentIndex: currentIndex ?? this.currentIndex,
      isCompleted: isCompleted ?? this.isCompleted,
      events: events ?? this.events,
    );
  }

  SessionTask? get currentTask => isCompleted ? null : tasks[currentIndex];
}

class ModuleSession {
  final String userId;
  final String moduleType;
  final void Function(List<LearningEvent> events)? onComplete;

  SessionState _state;
  final _uuid = const Uuid();
  DateTime _taskStartTime;

  ModuleSession({
    required this.userId,
    required this.moduleType,
    required List<SessionTask> tasks,
    List<LearningEvent> initialEvents = const [],
    this.onComplete,
  }) : _state = SessionState(
         tasks: tasks,
         currentIndex: initialEvents.length,
         isCompleted: initialEvents.length >= tasks.length,
         events: List.of(initialEvents),
       ),
       _taskStartTime = DateTime.now() {
    if (initialEvents.length > tasks.length)
      throw ArgumentError('Too many saved answers');
    for (var i = 0; i < initialEvents.length; i++) {
      if (initialEvents[i].user_id != userId ||
          initialEvents[i].object_id != tasks[i].id) {
        throw ArgumentError('Saved answers do not belong to this session');
      }
    }
  }

  SessionState get state => _state;

  void answerTask(dynamic answer, Evaluator evaluator) {
    if (_state.isCompleted) return;

    final sessionTask = _state.currentTask!;
    final score = evaluator.evaluate(sessionTask.task, answer);
    final isCorrect = score >= 1.0;

    final now = DateTime.now();
    final durationMs = now.difference(_taskStartTime).inMilliseconds;

    final event = LearningEvent(
      id: _uuid.v7(),
      user_id: userId,
      object_id: sessionTask.id,
      module_type: sessionTask.presentationMode ?? moduleType,
      created_at: now,
      duration_ms: durationMs,
      is_correct: isCorrect,
      score: score,
    );

    final nextIndex = _state.currentIndex + 1;
    final isCompleted = nextIndex >= _state.tasks.length;

    _state = _state.copyWith(
      currentIndex: nextIndex,
      isCompleted: isCompleted,
      events: [..._state.events, event],
    );

    _taskStartTime = DateTime.now();

    if (isCompleted && onComplete != null) {
      onComplete!(_state.events);
    }
  }
}
