import 'package:core/core.dart';
import 'package:learning_engine/learning_engine.dart';

String taskPrompt(Task task) => task.map(
  singleChoice: (t) => t.prompt,
  trueFalse: (t) => t.statement,
  matching: (t) => t.prompt,
  fillBlank: (t) => t.text,
  flashcard: (t) => t.front,
);

/// A single reference source for in-session feedback and the review notebook.
String taskReference(SessionTask entry) {
  final parts = <String>[
    entry.task.map(
      singleChoice: (t) => 'Doğru cevap: ${t.options[t.correct_index]}',
      trueFalse: (t) => t.is_true ? 'Doğru' : 'Yanlış',
      matching: (t) =>
          t.pairs.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
      fillBlank: (t) => 'Doğru cevap: ${t.blank_word}',
      flashcard: (t) => t.back,
    ),
    if (entry.task case TaskTrueFalse(:final explanation?)) explanation,
    ?entry.explanation,
  ];
  return parts
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toSet()
      .join('\n\n');
}
