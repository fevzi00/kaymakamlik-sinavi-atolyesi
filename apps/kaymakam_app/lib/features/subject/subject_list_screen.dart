import 'package:flutter/material.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:data_layer/data_layer.dart';
import 'package:learning_progress/learning_progress.dart';

import '../../core/study_data_builder.dart';
import '../../core/study_library.dart';
import '../../core/demo_catalog.dart';
import '../../theme/study_percentage.dart';
import '../../theme/mode_symbol.dart';
import '../session/study_launcher.dart';
import '../membership/study_access.dart';

class SubjectListScreen extends StatelessWidget {
  final ExamDatabase db;
  final SyncService syncService;
  final SessionType sessionType;
  final LearningMode initialMode;
  final bool embedded;
  final bool fixedMode;
  const SubjectListScreen({
    super.key,
    required this.db,
    required this.syncService,
    this.sessionType = SessionType.mockQuiz,
    this.initialMode = LearningMode.quiz,
    this.embedded = false,
    this.fixedMode = false,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: embedded ? null : AppBar(title: const Text('Konu defteri')),
    body: StudyDataBuilder(
      db: db,
      builder: (context, summary) => _SubjectBrowser(
        key: ValueKey(
          '${currentLearnerId()}/${hasFullStudyAccess(context, listen: true)}',
        ),
        db: db,
        user: currentLearnerId(),
        summary: summary,
        sessionType: sessionType,
        initialMode: initialMode,
        fixedMode: fixedMode,
      ),
    ),
  );
}

class _SubjectBrowser extends StatefulWidget {
  final ExamDatabase db;
  final String user;
  final StudySummary summary;
  final SessionType sessionType;
  final LearningMode initialMode;
  final bool fixedMode;
  const _SubjectBrowser({
    super.key,
    required this.db,
    required this.user,
    required this.summary,
    required this.sessionType,
    required this.initialMode,
    required this.fixedMode,
  });
  @override
  State<_SubjectBrowser> createState() => _SubjectBrowserState();
}

class _SubjectBrowserState extends State<_SubjectBrowser> {
  final search = TextEditingController();
  late LearningMode mode = widget.initialMode;
  Map<String, Map<LearningMode, int>>? counts;
  bool onlyAvailable = false, busy = false;
  String? error;
  int request = 0;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant _SubjectBrowser old) {
    super.didUpdateWidget(old);
    if (!identical(old.summary, widget.summary) ||
        old.sessionType != widget.sessionType) {
      load();
    }
  }

  @override
  void dispose() {
    request++;
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final ticket = ++request;
    setState(() {
      error = null;
      counts = null;
    });
    try {
      final result = await SessionBuilder(widget.db).countBySubject(
        type: widget.sessionType,
        userId: widget.user,
        allowedIds: await allowedStudyIds(context, widget.db),
      );
      if (mounted && ticket == request) setState(() => counts = result);
    } catch (_) {
      if (mounted && ticket == request) {
        setState(() => error = 'Konu içerikleri okunamadı.');
      }
    }
  }

  Future<void> open(String subject) async {
    if (busy || currentLearnerId() != widget.user) return;
    setState(() => busy = true);
    try {
      await chooseStudy(
        context,
        widget.db,
        subject,
        widget.sessionType,
        initialMode: mode,
        direct: true,
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final demo = !hasFullStudyAccess(context, listen: true);
    final visible = widget.summary.subjects
        .where(
          (s) =>
              studySearchKey(s.name).contains(studySearchKey(search.text)) &&
              (!onlyAvailable || (counts?[s.name]?[mode] ?? 0) > 0),
        )
        .toList();
    final poolName = widget.sessionType == SessionType.review
        ? 'Zamanı gelen tekrarlar'
        : widget.sessionType == SessionType.mistakes
        ? 'Yanlışlarım'
        : widget.sessionType == SessionType.learnNew
        ? 'Yeni sorular'
        : 'Tüm sorular';
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              Text(
                'KONU DEFTERİ',
                style: t.textTheme.labelSmall?.copyWith(
                  letterSpacing: 2,
                  color: c.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Bir konu,\nyeni bir sayfa.',
                style: t.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                demo ? demoDescription : 'Konunu seç ve öğrenmeye başla.',
                style: TextStyle(color: c.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.outlineVariant),
                ),
                child: Row(
                  children: [
                    ModeSymbol(mode: mode, color: c.primary),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Öğrenme biçimi',
                            style: t.textTheme.labelSmall?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                          if (widget.fixedMode)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                mode.title,
                                style: t.textTheme.titleMedium,
                              ),
                            )
                          else
                            DropdownButton<LearningMode>(
                              key: const ValueKey('subject-mode'),
                              value: mode,
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              items: [
                                for (final m in kaymakamLearningModes)
                                  DropdownMenuItem(
                                    value: m,
                                    child: Text(m.title),
                                  ),
                              ],
                              onChanged: busy
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() => mode = value);
                                      }
                                    },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text('Soru havuzu: $poolName', style: t.textTheme.bodySmall),
              const SizedBox(height: 20),
              TextField(
                controller: search,
                enabled: !busy,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Konu ara',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text('${visible.length} konu', style: t.textTheme.labelLarge),
                  FilterChip(
                    label: const Text('Yalnızca uygun konular'),
                    selected: onlyAvailable,
                    onSelected: busy || counts == null
                        ? null
                        : (value) => setState(() => onlyAvailable = value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (error != null)
                TextButton.icon(
                  onPressed: load,
                  icon: const Icon(Icons.refresh),
                  label: Text('$error Yeniden dene'),
                )
              else if (counts == null)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    widget.summary.subjects.isEmpty
                        ? 'Henüz çalışma içeriği bulunmuyor.'
                        : 'Bu arama ve mod için konu bulunamadı. Filtreyi veya öğrenme biçimini değiştirebilirsin.',
                  ),
                )
              else ...[
                for (final subject in visible)
                  _TopicCard(
                    subject: subject,
                    mode: mode,
                    available: counts![subject.name]?[mode] ?? 0,
                    locked: demo && !demoSubjects.contains(subject.name),
                    preview: demo && demoSubjects.contains(subject.name),
                    onUnlock: () =>
                        requireFullStudyAccess(context, subject.name),
                    onTap: busy ? null : () => open(subject.name),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Çalışılan soru oranı, mevcut soruların ne kadarını gördüğünü gösterir; sınav başarı puanı değildir.',
                  style: t.textTheme.bodySmall?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final SubjectSummary subject;
  final LearningMode mode;
  final int available;
  final bool locked, preview;
  final VoidCallback onUnlock;
  final VoidCallback? onTap;
  const _TopicCard({
    required this.subject,
    required this.mode,
    required this.available,
    required this.locked,
    required this.preview,
    required this.onUnlock,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: locked || available > 0 ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(subject.name, style: t.textTheme.titleLarge),
                    ),
                    const SizedBox(width: 10),
                    if (!locked)
                      Icon(
                        available == 0
                            ? Icons.info_outline
                            : Icons.arrow_forward,
                        size: 20,
                        color: c.onSurfaceVariant,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (locked) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: PremiumBadge(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bu konuyu Tam Erişim ile aç.',
                    style: t.textTheme.bodySmall,
                  ),
                ] else ...[
                  Text(
                    preview ? 'Ücretsiz önizleme' : mode.title,
                    style: TextStyle(
                      color: available > 0 ? c.primary : c.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (available == 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Bu havuz ve modda içerik yok. Üstten başka bir mod seç.',
                        style: t.textTheme.bodySmall,
                      ),
                    ),
                  const SizedBox(height: 20),
                  StudyPercentage(
                    value: subject.coverage,
                    label: 'Çalışılan sorular',
                  ),
                  if (preview)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: onUnlock,
                        icon: const Icon(Icons.lock_outline_rounded, size: 16),
                        label: const Text('Tüm soruları aç'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
