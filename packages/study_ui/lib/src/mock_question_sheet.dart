import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:learning_engine/learning_engine.dart';

/// The existing Kaymakamlık mock question sheet, shared without exam rules.
class MockQuestionSheet extends StatelessWidget {
  const MockQuestionSheet({
    super.key,
    required this.tasks,
    required this.answers,
    required this.flags,
    required this.index,
    required this.finished,
    required this.saving,
    required this.header,
    required this.onIndex,
    required this.onAnswer,
    required this.onFlag,
    required this.onFinish,
    this.locked = false,
    this.scrollController,
    this.compactNavigation = false,
  });
  final List<SessionTask> tasks;
  final List<int?> answers;
  final Set<int> flags;
  final int index;
  final bool finished, saving, locked;
  final bool compactNavigation;
  final ScrollController? scrollController;
  final Widget header;
  final ValueChanged<int> onIndex;
  final ValueChanged<int?> onAnswer;
  final VoidCallback onFlag, onFinish;
  Widget questionMap({VoidCallback? close}) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (var i = 0; i < tasks.length; i++)
        ChoiceChip(
          label: Text(
            '${i + 1}${flags.contains(i) ? ' ⚑' : ''}${answers[i] != null ? ' •' : ''}',
          ),
          selected: index == i,
          onSelected: saving
              ? null
              : (_) {
                  close?.call();
                  onIndex(i);
                },
        ),
    ],
  );

  Future<void> showQuestionMap(
    BuildContext context,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * .7,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Soru haritası',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                '${answers.where((a) => a != null).length} cevaplandı · ${flags.length} işaretli',
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: questionMap(close: () => Navigator.pop(sheetContext)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final entry = tasks[index];
    final question = entry.task as TaskSingleChoice;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            header,
            const SizedBox(height: 12),
            if (compactNavigation)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Soru ${index + 1} / ${tasks.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: saving ? null : () => showQuestionMap(context),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Soru haritası'),
                  ),
                ],
              )
            else
              questionMap(),
            const SizedBox(height: 20),
            if (!compactNavigation)
              Text(
                'Soru ${index + 1}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            const SizedBox(height: 12),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < question.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    backgroundColor: answers[index] == i
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: finished || locked || saving
                      ? null
                      : () => onAnswer(i),
                  child: Text(
                    '${String.fromCharCode(65 + i)}) ${question.options[i]}',
                  ),
                ),
              ),
            if (!finished)
              Wrap(
                spacing: 12,
                children: [
                  TextButton(
                    onPressed: saving || locked ? null : () => onAnswer(null),
                    child: const Text('Cevabı temizle'),
                  ),
                  TextButton(
                    onPressed: saving || locked ? null : onFlag,
                    child: Text(
                      flags.contains(index)
                          ? 'İşareti kaldır'
                          : 'Sonra bakmak için işaretle',
                    ),
                  ),
                ],
              ),
            if (finished)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        answers[index] == null
                            ? 'Boş bıraktın'
                            : 'Senin cevabın: ${String.fromCharCode(65 + answers[index]!)}',
                      ),
                      Text(
                        'Doğru cevap: ${String.fromCharCode(65 + question.correct_index)}',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.explanation ??
                            'Bu soru için açıklama bulunmuyor.',
                      ),
                    ],
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: index > 0 && !saving
                        ? () => onIndex(index - 1)
                        : null,
                    child: const Text('Önceki'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: index < tasks.length - 1 && !saving
                        ? () => onIndex(index + 1)
                        : null,
                    child: const Text('Sonraki'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (!finished)
              FilledButton(
                onPressed: saving || locked ? null : onFinish,
                child: Text(saving ? 'Kaydediliyor…' : 'Denemeyi bitir'),
              ),
          ],
        ),
      ),
    );
  }
}
