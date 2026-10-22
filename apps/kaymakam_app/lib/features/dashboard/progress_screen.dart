import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:learning_progress/learning_progress.dart';

import '../../core/study_data_builder.dart';
import '../../theme/study_percentage.dart';
import '../workshop/mosaic_points_panel.dart';

class ProgressScreen extends StatelessWidget {
  final ExamDatabase db;
  final bool embedded;
  const ProgressScreen({super.key, required this.db, this.embedded = false});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: embedded ? null : AppBar(title: const Text('Hedefim ve ilerlemem')),
    body: SafeArea(
      child: StudyDataBuilder(
        db: db,
        builder: (context, summary) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Kendi ritmini bul.',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Küçük ve sürdürülebilir bir günlük hedef seç. Her tamamladığın cevap bir adım; aynı sorunun tekrarları da sayılır.',
            ),
            const SizedBox(height: 20),
            GoalEditor(
              key: ValueKey(currentLearnerId()),
              db: db,
              user: currentLearnerId(),
              goal: summary.dailyGoal,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StudyPercentage(
                      value: summary.todayAnswers / summary.dailyGoal,
                      label: 'Günlük hedef',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      summary.todayAnswers >= summary.dailyGoal
                          ? 'Bugünkü hedefine ulaştın.'
                          : '${summary.dailyGoal - summary.todayAnswers} cevapla hedefine ulaşabilirsin.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Mozaik puanlarım',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Atölye ve günlük görev puanların ayrı birikir.'),
            const SizedBox(height: 16),
            MosaicPointsPanel(db: db, user: currentLearnerId()),
            const SizedBox(height: 24),
            Text(
              'Son 7 gün',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              '${summary.weeklyAnswers} cevap · ${summary.activeDays} aktif gün',
            ),
            const SizedBox(height: 16),
            WeekActivity(days: summary.week),
            const SizedBox(height: 12),
            Text(
              '${summary.selfRatedAnswers} cevap Önce Hatırla / Bilgi kartı öz değerlendirmesidir. Grafik çalışma miktarını gösterir, sınav başarısını değil.',
            ),
            const SizedBox(height: 20),
            Text(
              'Konu kapsamın',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Text(
              'Çalışılan farklı soru oranı; öğrenme veya sınav başarısı yüzdesi değildir.',
            ),
            if (summary.subjects.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'İçerik eklendiğinde konu ilerlemen burada görünecek.',
                ),
              ),
            for (final subject in summary.subjects)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      StudyPercentage(
                        value: subject.coverage,
                        label: 'Çalışılan sorular',
                      ),
                      if (subject.due > 0) ...[
                        const SizedBox(height: 10),
                        Text(
                          '${subject.due} sorunun tekrar zamanı geldi.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              'Günler cihazının yerel saatine göre hesaplanır. Kayıtlar bu cihazdaki çalışma geçmişine dayanır. Hedefi değiştirmek geçmiş cevaplarını değiştirmez.',
            ),
          ],
        ),
      ),
    ),
  );
}

class WeekActivity extends StatelessWidget {
  final List<StudyDay> days;
  const WeekActivity({super.key, required this.days});
  @override
  Widget build(BuildContext context) {
    final max = days.fold<int>(1, (m, d) => d.answers > m ? d.answers : m);
    const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final day in days)
              Semantics(
                label:
                    '${day.date.day}.${day.date.month}: ${day.answers} cevap',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          '${day.date.day}.${day.date.month} ${names[day.date.weekday - 1]}',
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: day.answers / max,
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 42,
                        child: Text('${day.answers}', textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class GoalEditor extends StatefulWidget {
  final ExamDatabase db;
  final String user;
  final int goal;
  const GoalEditor({
    super.key,
    required this.db,
    required this.user,
    required this.goal,
  });
  @override
  State<GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends State<GoalEditor> {
  bool saving = false;
  String? message;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Günlük hedef',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final value in StudyGoalRepository.choices)
                ChoiceChip(
                  label: Text('$value cevap'),
                  selected: value == widget.goal,
                  onSelected: saving
                      ? null
                      : (_) async {
                          if (widget.user != currentLearnerId()) return;
                          setState(() {
                            saving = true;
                            message = null;
                          });
                          try {
                            await StudyGoalRepository(widget.db)
                                .save(widget.user, value);
                            if (mounted) {
                              setState(
                                () => message = 'Günlük hedefin kaydedildi.',
                              );
                            }
                          } catch (_) {
                            if (mounted) {
                              setState(
                                () => message =
                                    'Hedef kaydedilemedi. Yeniden dene.',
                              );
                            }
                          } finally {
                            if (mounted) setState(() => saving = false);
                          }
                        },
                ),
            ],
          ),
          if (saving) const LinearProgressIndicator(),
          if (message != null) Text(message!, semanticsLabel: message),
        ],
      ),
    ),
  );
}
