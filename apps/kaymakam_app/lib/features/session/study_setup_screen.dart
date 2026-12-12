import 'package:flutter/material.dart';
import 'package:exam_engine/exam_engine.dart';

import '../../theme/mode_symbol.dart';

class StudyChoice {
  final String pool;
  final LearningMode mode;
  final int count;
  const StudyChoice(this.pool, this.mode, this.count);
}

const studyPools = {
  'learnNew': 'Yeni sorular',
  'mockQuiz': 'Tüm sorular',
  'mistakes': 'Yanlışlarım',
  'review': 'Tekrar zamanı gelenler',
  'bookmarks': 'İşaretliler',
};

class StudySetupScreen extends StatefulWidget {
  final String subject;
  final String initialPool;
  final bool allowPoolSelection;
  final LearningMode initialMode;
  final Future<Map<LearningMode, int>> Function(String pool)? loadAvailability;
  const StudySetupScreen({
    super.key,
    required this.subject,
    required this.initialPool,
    this.allowPoolSelection = true,
    this.initialMode = LearningMode.quiz,
    this.loadAvailability,
  });
  @override
  State<StudySetupScreen> createState() => _StudySetupScreenState();
}

class _StudySetupScreenState extends State<StudySetupScreen> {
  late String pool = widget.initialPool;
  late LearningMode mode = widget.initialMode;
  int count = 5;
  Map<LearningMode, int>? available;
  bool loading = false;
  String? error;
  int request = 0;

  @override
  void initState() {
    super.initState();
    refreshAvailability();
  }

  Future<void> refreshAvailability() async {
    final load = widget.loadAvailability;
    if (load == null) return;
    final ticket = ++request;
    setState(() {
      loading = true;
      error = null;
      available = null;
    });
    try {
      final result = await load(pool);
      if (!mounted || ticket != request) return;
      setState(() {
        available = result;
        loading = false;
      });
    } catch (_) {
      if (!mounted || ticket != request) return;
      setState(() {
        loading = false;
        error = 'Soru sayıları yüklenemedi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Çalışmanı tasarla')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        children: [
          Text(
            widget.subject,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Aynı konuyu farklı yollarla öğren. Önce soru havuzunu, sonra öğrenme biçimini seç.',
          ),
          const SizedBox(height: 24),
          const Text(
            '01 · HANGİ SORULAR?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (!widget.allowPoolSelection)
            const Text('Yalnızca çalışma merkezinde seçtiğin sorular'),
          if (widget.allowPoolSelection)
            Wrap(
              spacing: 8,
              children: [
                for (final entry in studyPools.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: pool == entry.key,
                    onSelected: (_) {
                      setState(() => pool = entry.key);
                      refreshAvailability();
                    },
                  ),
              ],
            ),
          const SizedBox(height: 24),
          const Text(
            '02 · ALTI ÖĞRENME MODU',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (loading) const LinearProgressIndicator(),
          if (error != null)
            TextButton(
              onPressed: refreshAvailability,
              child: Text('$error Yeniden dene'),
            ),
          for (final entry in kaymakamLearningModes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: mode == entry
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  leading: ModeSymbol(
                    mode: entry,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  selected: mode == entry,
                  title: Text(
                    entry.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(entry.description),
                  enabled:
                      !loading &&
                      error == null &&
                      (available == null || (available![entry] ?? 0) > 0),
                  trailing: mode == entry
                      ? Icon(
                          Icons.check_circle_outline,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap:
                      loading ||
                          error != null ||
                          (available != null && (available![entry] ?? 0) == 0)
                      ? null
                      : () => setState(() => mode = entry),
                ),
              ),
            ),
          const SizedBox(height: 14),
          const Text(
            '03 · OTURUM UZUNLUĞU',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final n in [5, 10, 15])
                ChoiceChip(
                  label: Text('$n soru'),
                  selected: count == n,
                  onSelected: (_) => setState(() => count = n),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Seçtiğin modla uyumlu içerikler kullanılır. Havuz daha küçükse mevcut sorularla başlarsın.',
          ),
          if (mode == LearningMode.recall)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Önce Hatırla: Bilgi kartları ve boşluk soruları kullanılır. Sonuç öz değerlendirmendir.',
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                loading
                    ? 'Uygun sorular kontrol ediliyor…'
                    : error != null
                    ? 'Soru sayıları için yeniden dene.'
                    : available != null && (available![mode] ?? 0) == 0
                    ? 'Bu havuzda seçili moda uygun soru yok. Başka bir mod veya havuz seç.'
                    : '${available == null
                          ? count
                          : (available![mode] ?? 0) < count
                          ? available![mode]
                          : count} soruluk çalışma hazır.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed:
                  loading ||
                      error != null ||
                      (available != null && (available![mode] ?? 0) == 0)
                  ? null
                  : () =>
                        Navigator.pop(context, StudyChoice(pool, mode, count)),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Çalışmaya başla'),
            ),
          ],
        ),
      ),
    ),
  );
}
