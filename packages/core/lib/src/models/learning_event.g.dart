// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learning_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LearningEvent _$LearningEventFromJson(Map<String, dynamic> json) =>
    _LearningEvent(
      id: json['id'] as String,
      user_id: json['user_id'] as String,
      object_id: json['object_id'] as String,
      module_type: json['module_type'] as String,
      created_at: DateTime.parse(json['created_at'] as String),
      duration_ms: (json['duration_ms'] as num).toInt(),
      is_correct: json['is_correct'] as bool,
      score: (json['score'] as num).toDouble(),
      meta: json['meta'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$LearningEventToJson(_LearningEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.user_id,
      'object_id': instance.object_id,
      'module_type': instance.module_type,
      'created_at': instance.created_at.toIso8601String(),
      'duration_ms': instance.duration_ms,
      'is_correct': instance.is_correct,
      'score': instance.score,
      'meta': instance.meta,
    };
