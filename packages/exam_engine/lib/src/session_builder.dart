import 'package:core/core.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:data_layer/data_layer.dart';

import 'dart:convert';

import 'learning_mode.dart';

enum SessionType {
  learnNew, // Konu Öğren
  review, // Tekrar
  mistakes, // Yanlışlardan Öğren
  mockQuiz, // Mini Quiz
}

class SessionBuilder {
  final ExamDatabase db;

  SessionBuilder(this.db);

  /// Uses the same parser and personal-pool rules as real sessions.
  Future<Map<String, Map<LearningMode, int>>> countBySubject({
    required SessionType type,
    required String userId,
    Set<String>? allowedIds,
  }) => db.transaction(() async {
    final tasks = await buildSession(
      type: type,
      userId: userId,
      limit: 2147483647,
      allowedIds: allowedIds,
    );
    final byId = {for (final task in tasks) task.id: task};
    final result = <String, Map<LearningMode, int>>{};
    for (final object in await db.select(db.contentObjects).get()) {
      final task = byId[object.id];
      if (task == null) continue;
      final payload = jsonDecode(object.payload) as Map<String, dynamic>;
      final subject = payload['subject_id'] ?? payload['subject'];
      if (subject is! String || subject.isEmpty) continue;
      final counts = result.putIfAbsent(subject, () => {});
      for (final mode
          in db.exam == ContentExam.splLevel1
              ? splLearningModes
              : kaymakamLearningModes) {
        if (acceptsLearningMode(task, mode) &&
            (mode != LearningMode.fillBlank || task.blankOptions.length >= 2)) {
          counts[mode] = (counts[mode] ?? 0) + 1;
        }
      }
    }
    return result;
  });

  Future<List<SessionTask>> buildSession({
    required SessionType type,
    int limit = 10,
    String? subjectId,
    String? topicId,
    String? subtopicId,
    String? userId,
    Set<String>? allowedIds,
    LearningMode? learningMode,
  }) async {
    if (limit <= 0) return [];
    // In a real app, this queries Drift using complex joins on user_item_states.
    // For MVP, we will fetch random tasks from content_objects.

    // 1. Fetch from Drift
    final objects = await db.select(db.contentObjects).get();
    if (type != SessionType.mockQuiz && userId == null) {
      throw ArgumentError('A userId is required for personal study sessions');
    }
    final states = await db.select(db.userItemStates).get();
    final byObject = {
      for (final state in states)
        if (state.userId == userId) state.objectId: state,
    };
    final now = DateTime.now();

    // Filter tasks
    final taskObjects = objects.where((o) {
      if (o.objectType != 'task') return false;
      if (allowedIds != null && !allowedIds.contains(o.id)) return false;
      final state = byObject[o.id];
      if (type == SessionType.learnNew && state != null) return false;
      if (type == SessionType.mistakes &&
          (state == null || state.consecutiveCorrects != 0))
        return false;
      if (type == SessionType.review &&
          (state?.nextReviewAt == null || state!.nextReviewAt!.isAfter(now)))
        return false;
      try {
        final payload = jsonDecode(o.payload) as Map<String, dynamic>;
        if (!isPlayableContentPayload(payload)) return false;
        if (topicId != null && payload['topic_id'] != topicId) return false;
        if (subtopicId != null && payload['subtopic_id'] != subtopicId)
          return false;
        return subjectId == null ||
            payload['subject_id'] == subjectId ||
            payload['subject'] == subjectId;
      } catch (_) {
        return false;
      }
    }).toList();
    taskObjects.shuffle();
    final selected = taskObjects;

    // 2. Parse payload into Task models
    final sessionTasks = <SessionTask>[];
    for (final obj in selected) {
      try {
        final payloadStr = obj.payload;
        final jsonMap = jsonDecode(payloadStr) as Map<String, dynamic>;
        final taskModel = _taskFromPayload(obj.kind, jsonMap);
        final blankOptions = taskModel is TaskFillBlank
            ? blankChoices(taskModel, jsonMap)
            : <String>[];
        if (learningMode == LearningMode.fillBlank && blankOptions.length < 2)
          continue;
        final source = jsonMap['source'] is Map<String, dynamic>
            ? jsonMap['source'] as Map<String, dynamic>
            : const <String, dynamic>{};
        final authoredMode = jsonMap['production_mode'] as String?;
        if (authoredMode != null &&
            !LearningMode.values.any(
              (m) => m.name == authoredMode && m.accepts(taskModel),
            ))
          continue;
        final entry = SessionTask(
          id: obj.id,
          task: taskModel,
          explanation: jsonMap['explanation'] as String?,
          blankOptions: blankOptions,
          difficulty: contentDifficulty(jsonMap['difficulty']),
          authoredMode: authoredMode,
          topic: jsonMap['topic'] as String?,
          subtopic: jsonMap['subtopic'] as String?,
          sourceTitle: source['title'] as String?,
          sourceLocation: source['location'] as String?,
          sourceReference: jsonMap['source_reference'] as String?,
        );
        if (learningMode != null && !acceptsLearningMode(entry, learningMode))
          continue;
        sessionTasks.add(entry);
        if (sessionTasks.length >= limit) break;
      } catch (e) {
        print('Failed to parse task ${obj.id}: $e');
      }
    }

    return sessionTasks;
  }

  /// Converts the published content contract into the runtime task model.
  /// Keeping this adapter here lets authored content evolve independently from
  /// Flutter's UI-oriented Freezed representation.
  Task _taskFromPayload(String? kind, Map<String, dynamic> payload) {
    switch (kind) {
      case 'single_choice':
        final rawOptions = payload['options'] as List;
        final usesContractOptions =
            rawOptions.isNotEmpty && rawOptions.first is Map;
        final options = usesContractOptions
            ? List<Map<String, dynamic>>.from(rawOptions)
            : <Map<String, dynamic>>[
                for (var index = 0; index < rawOptions.length; index++)
                  {
                    'key': index.toString(),
                    'text': rawOptions[index] as String,
                  },
              ];
        final correct = payload['correct'] ?? payload['correctOptionIndex'];
        final correctIndex = correct is int
            ? correct
            : options.indexWhere(
                (option) => option['key'] == correct.toString(),
              );
        if (correctIndex < 0 || correctIndex >= options.length)
          throw const FormatException('Correct option is missing');
        return Task.singleChoice(
          prompt: (payload['stem'] ?? payload['prompt']) as String,
          options: options.map((option) => option['text'] as String).toList(),
          correct_index: correctIndex,
        );
      case 'true_false':
        return Task.trueFalse(
          statement: payload['statement'] as String,
          is_true: (payload['is_true'] ?? payload['isTrue']) as bool,
          explanation:
              (payload['why_false'] ?? payload['explanation']) as String?,
        );
      case 'fill_blank':
        final blanks = payload['blanks'] as List;
        final firstBlank = blanks.first;
        final answers = firstBlank is Map<String, dynamic>
            ? List<String>.from(firstBlank['answers'] as List)
            : <String>[firstBlank as String];
        return Task.fillBlank(
          text:
              (payload['template'] ?? payload['text'] ?? payload['prompt'])
                  as String,
          blank_word: answers.first,
          aliases: [
            ...answers.skip(1),
            ...List<String>.from(
              payload['aliases'] as List? ?? const <String>[],
            ),
          ],
        );
      case 'matching':
        final pairs = <String, String>{
          for (final pair in payload['pairs'] as List)
            (pair as Map<String, dynamic>)['left'] as String:
                pair['right'] as String,
        };
        return Task.matching(
          prompt: (payload['prompt'] ?? 'Eşleştiriniz.') as String,
          pairs: pairs,
          distractors: List<String>.from(
            payload['extra_rights'] as List? ?? const <String>[],
          ),
        );
      case 'flashcard':
        return Task.flashcard(
          front: payload['front'] as String,
          back: payload['back'] as String,
        );
      default:
        throw FormatException('Unsupported task kind: $kind');
    }
  }
}

int? contentDifficulty(Object? value) => switch (value) {
  1 || 'easy' => 1,
  2 || 'medium' => 2,
  3 || 'hard' => 3,
  _ => null,
};

String _choiceKey(String value) =>
    value.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

/// Only authored distractors; aliases of the answer must never be wrong choices.
List<String> blankChoices(TaskFillBlank task, Map<String, dynamic> payload) {
  final valid = {task.blank_word, ...task.aliases}.map(_choiceKey).toSet();
  final choices = <String, String>{
    _choiceKey(task.blank_word): task.blank_word.trim(),
  };
  for (final raw in [payload['options'], payload['distractors']]) {
    if (raw is! List) continue;
    for (final value in raw.whereType<String>()) {
      final key = _choiceKey(value);
      if (key.isNotEmpty && !valid.contains(key))
        choices.putIfAbsent(key, () => value.trim());
    }
  }
  if (choices.length < 2) return [];
  return choices.values.toList()..shuffle();
}
