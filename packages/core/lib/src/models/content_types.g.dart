// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_types.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemFact _$ItemFactFromJson(Map<String, dynamic> json) => ItemFact(
  statement: json['statement'] as String,
  prompt: json['prompt'] as String?,
  aliases:
      (json['aliases'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$ItemFactToJson(ItemFact instance) => <String, dynamic>{
  'statement': instance.statement,
  'prompt': instance.prompt,
  'aliases': instance.aliases,
  'runtimeType': instance.$type,
};

ItemTerm _$ItemTermFromJson(Map<String, dynamic> json) => ItemTerm(
  word: json['word'] as String,
  definition: json['definition'] as String,
  aliases:
      (json['aliases'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$ItemTermToJson(ItemTerm instance) => <String, dynamic>{
  'word': instance.word,
  'definition': instance.definition,
  'aliases': instance.aliases,
  'runtimeType': instance.$type,
};

TaskSingleChoice _$TaskSingleChoiceFromJson(Map<String, dynamic> json) =>
    TaskSingleChoice(
      prompt: json['prompt'] as String,
      options: (json['options'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      correct_index: (json['correct_index'] as num).toInt(),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$TaskSingleChoiceToJson(TaskSingleChoice instance) =>
    <String, dynamic>{
      'prompt': instance.prompt,
      'options': instance.options,
      'correct_index': instance.correct_index,
      'runtimeType': instance.$type,
    };

TaskTrueFalse _$TaskTrueFalseFromJson(Map<String, dynamic> json) =>
    TaskTrueFalse(
      statement: json['statement'] as String,
      is_true: json['is_true'] as bool,
      explanation: json['explanation'] as String?,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$TaskTrueFalseToJson(TaskTrueFalse instance) =>
    <String, dynamic>{
      'statement': instance.statement,
      'is_true': instance.is_true,
      'explanation': instance.explanation,
      'runtimeType': instance.$type,
    };

TaskFlashcard _$TaskFlashcardFromJson(Map<String, dynamic> json) =>
    TaskFlashcard(
      front: json['front'] as String,
      back: json['back'] as String,
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$TaskFlashcardToJson(TaskFlashcard instance) =>
    <String, dynamic>{
      'front': instance.front,
      'back': instance.back,
      'aliases': instance.aliases,
      'runtimeType': instance.$type,
    };

TaskMatching _$TaskMatchingFromJson(Map<String, dynamic> json) => TaskMatching(
  prompt: json['prompt'] as String,
  pairs: Map<String, String>.from(json['pairs'] as Map),
  distractors:
      (json['distractors'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$TaskMatchingToJson(TaskMatching instance) =>
    <String, dynamic>{
      'prompt': instance.prompt,
      'pairs': instance.pairs,
      'distractors': instance.distractors,
      'runtimeType': instance.$type,
    };

TaskFillBlank _$TaskFillBlankFromJson(Map<String, dynamic> json) =>
    TaskFillBlank(
      text: json['text'] as String,
      blank_word: json['blank_word'] as String,
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      hint: json['hint'] as String?,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$TaskFillBlankToJson(TaskFillBlank instance) =>
    <String, dynamic>{
      'text': instance.text,
      'blank_word': instance.blank_word,
      'aliases': instance.aliases,
      'hint': instance.hint,
      'runtimeType': instance.$type,
    };
