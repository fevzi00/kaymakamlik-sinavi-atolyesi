import 'package:flutter/material.dart';
import 'package:core/core.dart';

class TaskFlashcardWidget extends StatefulWidget {
  final TaskFlashcard task;
  final ValueChanged<int> onAnswer;

  const TaskFlashcardWidget({
    super.key,
    required this.task,
    required this.onAnswer,
  });

  @override
  State<TaskFlashcardWidget> createState() => _TaskFlashcardWidgetState();
}

class _TaskFlashcardWidgetState extends State<TaskFlashcardWidget> {
  bool _revealed = false;
  bool _answered = false;

  void _rate(int value) {
    if (_answered) return;
    setState(() => _answered = true);
    widget.onAnswer(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.task.front,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        if (!_revealed)
          FilledButton(
            onPressed: () => setState(() => _revealed = true),
            child: const Text('Cevabı Göster'),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'REFERANS',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.task.back,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Kendini nasıl değerlendirirsin?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in {
                0: 'Tekrar görmeliyim',
                1: 'Zorlandım',
                2: 'Hatırladım',
                3: 'Kolaydı',
              }.entries)
                OutlinedButton(
                  onPressed: _answered ? null : () => _rate(entry.key),
                  child: Text(entry.value),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
