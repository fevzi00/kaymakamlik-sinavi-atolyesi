import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core/core.dart';

import 'answer_option.dart';

class TaskMCQWidget extends StatefulWidget {
  final TaskSingleChoice task;
  final ValueChanged<int> onAnswer;
  const TaskMCQWidget({super.key, required this.task, required this.onAnswer});
  @override
  State<TaskMCQWidget> createState() => _TaskMCQWidgetState();
}

class _TaskMCQWidgetState extends State<TaskMCQWidget> {
  int? _selectedIndex;
  void _handleTap(int index) {
    if (_selectedIndex != null) return;
    setState(() => _selectedIndex = index);
    HapticFeedback.lightImpact();
    widget.onAnswer(index);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.task.prompt, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 24),
      for (final option in widget.task.options.asMap().entries)
        AnswerOption(
          label: option.value,
          marker: '${String.fromCharCode(65 + option.key)}.',
          selected: _selectedIndex == option.key,
          correct: _selectedIndex == null
              ? null
              : option.key == widget.task.correct_index
              ? true
              : _selectedIndex == option.key
              ? false
              : null,
          onTap: _selectedIndex == null ? () => _handleTap(option.key) : null,
        ),
    ],
  );
}
