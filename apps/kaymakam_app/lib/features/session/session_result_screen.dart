import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:learning_engine/learning_engine.dart';

import '../../theme/app_home_scope.dart';
import '../../theme/mode_symbol.dart';
import 'task_reference.dart';

class SessionResultScreen extends StatefulWidget {
  final List<LearningEvent> events;
  final List<SessionTask> tasks;
  final String? subject;
  final LearningMode? learningMode;
  final int? workshopScore;
  final int? dailyStreak;
  final String? workshopLevel;
  final void Function(BuildContext)? onHistory;
  const SessionResultScreen({
    super.key,
    required this.events,
    this.tasks = const [],
    this.subject,
    this.learningMode,
    this.workshopScore,
    this.dailyStreak,
    this.workshopLevel,
    this.onHistory,
  });
  @override
  State<SessionResultScreen> createState() => _SessionResultScreenState();
}

class _SessionResultScreenState extends State<SessionResultScreen> {
  bool onlyReview = true;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final events = widget.events;
    final workshop = widget.workshopScore != null;
    final correct = events.where((e) => e.is_correct).length;
    final remaining = events.length - correct;
    final selfRated =
        widget.learningMode == LearningMode.recall ||
        widget.learningMode == LearningMode.flashcard;
    final percent = events.isEmpty
        ? 0
        : (100 * correct / events.length).round();
    final byId = {for (final task in widget.tasks) task.id: task};
    final visible = events.where((e) => !onlyReview || !e.is_correct).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Çalışma özeti'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              children: [
                if (widget.dailyStreak != null)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: MediaQuery.of(context).disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 650),
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.scale(
                        scale: .92 + .08 * value,
                        child: child,
                      ),
                    ),
                    child: Card(
                      color: c.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: c.primary,
                              size: 42,
                            ),
                            const SizedBox(height: 8),
                            const Text('Günlük görev tamamlandı!'),
                            Text(
                              '${widget.dailyStreak} günlük Mozaik serisi',
                              style: t.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    if (widget.learningMode case final mode?) ...[
                      ModeSymbol(mode: mode, color: c.primary, size: 32),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        'ÇALIŞMA DEFTERİ',
                        style: t.textTheme.labelSmall?.copyWith(
                          letterSpacing: 2,
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  events.isEmpty
                      ? 'Yeni bir sayfa aç.'
                      : 'Bir adım daha\nilerledin.',
                  style: t.textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  '${widget.subject ?? "Çalışma"} · ${workshop ? "Mozaik Atölye / ${widget.workshopLevel}" : widget.learningMode?.title ?? "Karışık çalışma"}',
                  style: TextStyle(color: c.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: c.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        workshop
                            ? '${widget.workshopScore}'
                            : events.isEmpty
                            ? '—'
                            : '%$percent',
                        style: t.textTheme.displaySmall?.copyWith(
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        workshop
                            ? 'Kişisel öğrenme puanın'
                            : selfRated
                            ? 'Öz değerlendirmene göre hatırlama'
                            : 'Bu oturumdaki doğru cevap oranı',
                      ),
                      const SizedBox(height: 20),
                      if (!workshop)
                        LinearProgressIndicator(
                          value: events.isEmpty ? 0 : correct / events.length,
                          minHeight: 3,
                        ),
                      const SizedBox(height: 18),
                      if (!workshop)
                        Wrap(
                          spacing: 24,
                          runSpacing: 14,
                          children: [
                            _Metric(value: '${events.length}', label: 'cevap'),
                            _Metric(
                              value: '$correct',
                              label: selfRated ? 'hatırlanan' : 'doğru',
                            ),
                            _Metric(
                              value: '$remaining',
                              label: 'tekrar edilecek',
                            ),
                          ],
                        ),
                      const SizedBox(height: 18),
                      Text(
                        events.isEmpty
                            ? 'Bu oturumda kaydedilmiş cevap yok.'
                            : 'Cevapların ve ilerlemen kaydedildi.',
                        style: t.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  workshop
                      ? '20 soruluk mozaiği tamamladın. Puanın kişisel günlüğünde; kullanıcılar arası sıralama yapılmaz.'
                      : selfRated
                      ? 'Bu oran kendi değerlendirmeni yansıtır; otomatik bilgi ölçümü değildir.'
                      : 'Bu oran yalnızca bu çalışmaya aittir; sınav başarı tahmini değildir.',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                Text('Cevaplarına dön', style: t.textTheme.headlineSmall),
                const SizedBox(height: 8),
                const Text(
                  'Referansları yeniden oku, önemli ayrımları pekiştir.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('Tekrar edilecek ($remaining)'),
                      selected: onlyReview,
                      onSelected: (_) => setState(() => onlyReview = true),
                    ),
                    ChoiceChip(
                      label: Text('Tüm cevaplar (${events.length})'),
                      selected: !onlyReview,
                      onSelected: (_) => setState(() => onlyReview = false),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      events.isEmpty
                          ? 'İlk çalışmandan sonra cevapların burada görünecek.'
                          : 'Bu çalışmada tekrar olarak işaretlenen cevap yok. Tüm cevaplarını inceleyebilir veya başka bir modla devam edebilirsin.',
                    ),
                  ),
                for (final event in visible)
                  Card(
                    child: ExpansionTile(
                      key: ValueKey('review-${event.id}'),
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                      title: Text(
                        byId.containsKey(event.object_id)
                            ? taskPrompt(byId[event.object_id]!.task)
                            : 'Soru içeriği bulunamadı',
                      ),
                      subtitle: Text(
                        event.is_correct
                            ? ((selfRated || isSelfRatedEvent(event))
                                  ? 'Hatırlanan · referansı incele'
                                  : 'Doğru · referansı incele')
                            : 'Tekrar edilecek · referansı incele',
                        style: t.textTheme.bodySmall?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      children: [
                        const Divider(),
                        const SizedBox(height: 16),
                        SelectableText(
                          byId.containsKey(event.object_id)
                              ? taskReference(byId[event.object_id]!)
                              : 'Bu sorunun içeriği artık bu oturumda bulunmuyor. Cevap kaydın korunuyor.',
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                if (widget.onHistory != null)
                  OutlinedButton.icon(
                    onPressed: () => widget.onHistory!(context),
                    icon: const Icon(Icons.history_rounded),
                    label: const Text('Puan geçmişim'),
                  ),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Çalışmaya devam et'),
                ),
                TextButton(
                  onPressed: () => AppHomeScope.returnHome(context),
                  child: const Text('Ana sayfaya dön'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String value;
  final String label;
  const _Metric({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: Theme.of(context).textTheme.titleLarge),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
