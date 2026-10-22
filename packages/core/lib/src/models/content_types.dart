import 'package:freezed_annotation/freezed_annotation.dart';

part 'content_types.freezed.dart';
part 'content_types.g.dart';

@freezed
sealed class Item with _$Item {
  const Item._();

  const factory Item.fact({
    required String statement,
    String? prompt,
    @Default([]) List<String> aliases,
  }) = ItemFact;

  const factory Item.term({
    required String word,
    required String definition,
    @Default([]) List<String> aliases,
  }) = ItemTerm;

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);
}

@freezed
sealed class Task with _$Task {
  const Task._();

  const factory Task.singleChoice({
    required String prompt,
    required List<String> options,
    required int correct_index,
  }) = TaskSingleChoice;

  const factory Task.trueFalse({
    required String statement,
    required bool is_true,
    String? explanation,
  }) = TaskTrueFalse;

  const factory Task.flashcard({
    required String front,
    required String back,
    @Default([]) List<String> aliases,
  }) = TaskFlashcard;

  const factory Task.matching({
    required String prompt,
    required Map<String, String> pairs,
    @Default([]) List<String> distractors,
  }) = TaskMatching;

  const factory Task.fillBlank({
    required String text,
    required String blank_word,
    @Default([]) List<String> aliases,
    String? hint,
  }) = TaskFillBlank;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
