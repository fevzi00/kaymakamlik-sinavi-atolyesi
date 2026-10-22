import 'package:flutter/material.dart';
import 'package:core/core.dart';

class TaskMatchingWidget extends StatefulWidget {
  final TaskMatching task;
  final ValueChanged<Map<String, String>> onAnswer;

  const TaskMatchingWidget({
    super.key,
    required this.task,
    required this.onAnswer,
  });

  @override
  State<TaskMatchingWidget> createState() => _TaskMatchingWidgetState();
}

class _TaskMatchingWidgetState extends State<TaskMatchingWidget> {
  late final List<String> _options;
  final Map<String, String> _answers = {};
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _options = {
      ...widget.task.pairs.values,
      ...widget.task.distractors,
    }.toList()..shuffle();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.task.prompt, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),
        const Text(
          'Her kavram için karşılığını seç. Kontrol etmeden önce seçimlerini değiştirebilirsin.',
        ),
        const SizedBox(height: 16),
        for (final left in widget.task.pairs.keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DropdownButtonFormField<String>(
              key: ValueKey(left),
              isExpanded: true,
              decoration: InputDecoration(
                labelText: left,
                border: const OutlineInputBorder(),
              ),
              hint: const Text('Karşılığını seç'),
              items: [
                for (final option in _options)
                  DropdownMenuItem(value: option, child: Text(option)),
              ],
              onChanged: _submitted
                  ? null
                  : (value) => setState(() => _answers[left] = value!),
            ),
          ),
        ElevatedButton(
          onPressed: _submitted || _answers.length != widget.task.pairs.length
              ? null
              : () {
                  setState(() => _submitted = true);
                  widget.onAnswer(Map.of(_answers));
                },
          child: const Text('Eşleştirmeleri kontrol et'),
        ),
      ],
    );
  }
}
