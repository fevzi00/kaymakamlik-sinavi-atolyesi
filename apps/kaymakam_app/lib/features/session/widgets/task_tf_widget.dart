import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core/core.dart';

import 'answer_option.dart';

class TaskTFWidget extends StatefulWidget {
  final TaskTrueFalse task;
  final ValueChanged<bool> onAnswer;
  const TaskTFWidget({super.key, required this.task, required this.onAnswer});
  @override
  State<TaskTFWidget> createState() => _TaskTFWidgetState();
}

class _TaskTFWidgetState extends State<TaskTFWidget> {
  bool? _selected;
  void _answer(bool value) {
    if (_selected != null) return;
    setState(() => _selected = value);
    HapticFeedback.lightImpact();
    widget.onAnswer(value);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.task.statement,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      Text(
        'Önermeyi değerlendir.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 24),
      for (final value in [true, false])
        AnswerOption(
          label: value ? 'Doğru' : 'Yanlış',
          marker: value ? '✓' : '×',
          selected: _selected == value,
          correct: _selected == null
              ? null
              : value == widget.task.is_true
              ? true
              : _selected == value
              ? false
              : null,
          onTap: _selected == null ? () => _answer(value) : null,
        ),
    ],
  );
}
