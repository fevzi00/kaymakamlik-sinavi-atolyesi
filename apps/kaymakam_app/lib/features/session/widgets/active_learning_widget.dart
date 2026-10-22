import 'package:core/core.dart';

import 'answer_option.dart';

import 'package:flutter/material.dart';
import 'package:question_engine/question_engine.dart';

class RecallEvaluator implements Evaluator<Task, bool> {
  @override
  double evaluate(Task task, bool answer) => answer ? 1 : 0;
}

/// No automatic semantic grading: the learner compares against authored text.
class RecallWidget extends StatefulWidget {
  final Task task;
  final ValueChanged<bool> onAnswer;
  const RecallWidget({super.key, required this.task, required this.onAnswer});
  @override
  State<RecallWidget> createState() => _RecallWidgetState();
}

class _RecallWidgetState extends State<RecallWidget> {
  bool revealed = false, submitted = false;

  @override
  Widget build(BuildContext context) {
    final prompt = widget.task is TaskFlashcard
        ? (widget.task as TaskFlashcard).front
        : (widget.task as TaskFillBlank).text;
    final reference = widget.task is TaskFlashcard
        ? (widget.task as TaskFlashcard).back
        : (widget.task as TaskFillBlank).blank_word;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '01  HATIRLA → 02  KARŞILAŞTIR',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(prompt, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 20),
        const Text('Cevabı zihninde düşün. Hazır olduğunda karşılaştır.'),
        const SizedBox(height: 12),
        if (!revealed)
          FilledButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() => revealed = true);
            },
            child: Text('Referans cevabı aç'),
          ),
        if (revealed) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(reference),
            ),
          ),
          Text(
            'Hatırladığın bilgi ile cevabı karşılaştır. Ana fikir ve önemli ayrıntılar örtüşüyor mu?',
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: submitted
                ? null
                : () {
                    setState(() => submitted = true);
                    widget.onAnswer(false);
                  },
            child: Text('Eksik kaldı · tekrar edeceğim'),
          ),
          FilledButton(
            onPressed: submitted
                ? null
                : () {
                    setState(() => submitted = true);
                    widget.onAnswer(true);
                  },
            child: Text('Cevabım örtüşüyor'),
          ),
        ],
      ],
    );
  }
}

String compassFeedback(bool correct, int confidence) => correct
    ? confidence == 2
          ? 'Sağlam karar: Cevabın ve eminliğin örtüşüyor.'
          : 'Doğru yöndesin: Açıklamayı inceleyerek bilgini sağlamlaştır.'
    : confidence == 2
    ? 'Kör nokta: Emin olduğun cevabı yeniden düşün. Hangi ayrım gözünden kaçtı?'
    : 'Gelişim alanı: Tereddüdünü doğru fark ettin. Şimdi ayrımı netleştir.';

class CompassWidget extends StatefulWidget {
  final TaskSingleChoice task;
  final void Function(int answer, int confidence) onAnswer;
  const CompassWidget({super.key, required this.task, required this.onAnswer});
  @override
  State<CompassWidget> createState() => _CompassWidgetState();
}

class _CompassWidgetState extends State<CompassWidget> {
  int? selected, confidence;
  bool submitted = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'KARAR → EMİNLİK → GERİ BİLDİRİM',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      const SizedBox(height: 16),
      Text(widget.task.prompt, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      for (final option in widget.task.options.asMap().entries)
        AnswerOption(
          label: option.value,
          marker: '${String.fromCharCode(65 + option.key)}.',
          selected: selected == option.key,
          correct: !submitted
              ? null
              : option.key == widget.task.correct_index
              ? true
              : selected == option.key
              ? false
              : null,
          onTap: submitted ? null : () => setState(() => selected = option.key),
        ),
      Text('Bu kararından ne kadar eminsin?'),
      Wrap(
        spacing: 8,
        children: [
          for (final entry in [
            'Tahmin',
            'Kararsızım',
            'Eminim',
          ].asMap().entries)
            ChoiceChip(
              label: Text(entry.value),
              selected: confidence == entry.key,
              onSelected: submitted
                  ? null
                  : (_) => setState(() => confidence = entry.key),
            ),
        ],
      ),
      const SizedBox(height: 12),
      if (!submitted)
        FilledButton(
          onPressed: selected == null || confidence == null
              ? null
              : () {
                  FocusScope.of(context).unfocus();
                  setState(() => submitted = true);
                  widget.onAnswer(selected!, confidence!);
                },
          child: Text('Pusulamı kontrol et'),
        ),
    ],
  );
}
