import 'dart:convert';

import 'package:core/core.dart';

const pilotAssetPath = 'packages/pilot_content/assets/constitution.json';

class PilotQuestion {
  final String id, kind, prompt, answer, explanation;
  final int article;
  final List<String> options;
  const PilotQuestion({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.answer,
    required this.explanation,
    required this.article,
    required this.options,
  });

  Task get task => switch (kind) {
    'single_choice' => Task.singleChoice(
      prompt: prompt,
      options: options,
      correct_index: options.indexOf(answer),
    ),
    'true_false' => Task.trueFalse(
      statement: prompt,
      is_true: answer == 'true',
    ),
    'fill_blank' => Task.fillBlank(text: prompt, blank_word: answer),
    'flashcard' => Task.flashcard(front: prompt, back: answer),
    _ => throw const FormatException('Desteklenmeyen pilot soru türü'),
  };
}

List<PilotQuestion> parsePilot(String raw) {
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final questions = data['questions'] as List;
  if (questions.isEmpty) throw const FormatException('Pilot içerik boş');
  return questions.asMap().entries.map((entry) {
    final q = entry.value as Map<String, dynamic>;
    final item = PilotQuestion(
      id: 'constitution-v1-${entry.key + 1}',
      kind: q['kind'] as String,
      prompt: q['prompt'] as String,
      answer: q['answer'] as String,
      explanation: q['explanation'] as String,
      article: q['article'] as int,
      options: List<String>.from(q['options'] as List),
    );
    if (item.prompt.trim().isEmpty ||
        item.answer.trim().isEmpty ||
        item.article < 1 ||
        item.article > 11 ||
        (item.kind == 'single_choice' &&
            (item.options.length < 2 || !item.options.contains(item.answer))) ||
        (item.kind == 'true_false' &&
            !['true', 'false'].contains(item.answer)) ||
        (item.kind == 'fill_blank' &&
            '___'.allMatches(item.prompt).length != 1)) {
      throw FormatException('Geçersiz pilot sorusu: ${item.id}');
    }
    item.task; // Validate the supported type before opening the screen.
    return item;
  }).toList();
}

class PilotReview {
  final Set<String> issues = {};
  String note = '';
  Map<String, dynamic> toJson(PilotQuestion q) => {
    'question_id': q.id,
    'kind': q.kind,
    'prompt': q.prompt,
    'article': q.article,
    'expected_answer': q.answer,
    'issues': issues.toList()..sort(),
    'note': note,
  };
}

String pilotReport(
  List<PilotQuestion> questions,
  Map<String, PilotReview> reviews,
) => const JsonEncoder.withIndent('  ').convert({
  'format': 'pilot-review-v1',
  'pilot_version': 'constitution-v1',
  'created_at': DateTime.now().toUtc().toIso8601String(),
  'source': 'https://www.anayasa.gov.tr/tr/mevzuat/anayasa/',
  'verification':
      'İkinci resmî kaynak kontrolü bekliyor. Yayınlanmamış taslak.',
  'reviews': [
    for (final q in questions)
      if (reviews[q.id] case final review?)
        if (review.issues.isNotEmpty || review.note.trim().isNotEmpty)
          review.toJson(q),
  ],
});
