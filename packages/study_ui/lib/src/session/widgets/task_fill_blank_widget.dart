import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:question_engine/question_engine.dart';

import 'answer_option.dart';

class TaskFillBlankWidget extends StatefulWidget {
  final TaskFillBlank task;
  final List<String> options;
  final ValueChanged<String> onAnswer;
  const TaskFillBlankWidget({
    super.key,
    required this.task,
    required this.onAnswer,
    this.options = const [],
  });
  @override
  State<TaskFillBlankWidget> createState() => _TaskFillBlankWidgetState();
}

class _TaskFillBlankWidgetState extends State<TaskFillBlankWidget> {
  String? selected;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.task.text, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      const Text('Boşluğa uygun kavramı seç.'),
      const SizedBox(height: 24),
      if (widget.options.length < 2)
        const Text(
          'Bu sorunun seçenekleri henüz hazırlanmadı. Başka bir soruyla devam edebilirsin.',
        ),
      for (final option in widget.options.asMap().entries)
        AnswerOption(
          marker: '${String.fromCharCode(65 + option.key)}.',
          label: option.value,
          selected: selected == option.value,
          correct: selected == null
              ? null
              : FillBlankEvaluator().evaluate(widget.task, option.value) >= 1
              ? true
              : selected == option.value
              ? false
              : null,
          onTap: selected == null
              ? () {
                  setState(() => selected = option.value);
                  HapticFeedback.selectionClick();
                  widget.onAnswer(option.value);
                }
              : null,
        ),
    ],
  );
}
