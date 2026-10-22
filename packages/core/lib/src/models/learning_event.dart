import 'package:freezed_annotation/freezed_annotation.dart';

part 'learning_event.freezed.dart';
part 'learning_event.g.dart';

@freezed
sealed class LearningEvent with _$LearningEvent {
  const LearningEvent._();

  const factory LearningEvent({
    required String id, // uuid v7
    required String user_id,
    required String object_id, // e.g. task ID or item ID
    required String module_type, // e.g. 'mock', 'mini_quiz', 'learn'
    required DateTime created_at,
    required int duration_ms,
    required bool is_correct,
    required double score,
    Map<String, dynamic>? meta,
  }) = _LearningEvent;

  factory LearningEvent.fromJson(Map<String, dynamic> json) => _$LearningEventFromJson(json);
}
