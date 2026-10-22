import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:learning_progress/learning_progress.dart';

import '../../core/study_data_builder.dart';
import '../../theme/mode_symbol.dart';
import '../../theme/app_theme.dart';
import '../../theme/study_percentage.dart';
import '../../core/demo_catalog.dart';
import '../../core/app_identity.dart';
import '../membership/study_access.dart';
import '../subject/subject_list_screen.dart';
import '../subject/study_library_screen.dart';
import '../session/study_launcher.dart';
import '../pilot/pilot_screen.dart';
import 'progress_screen.dart';
import '../workshop/workshop_screen.dart';
import '../mock/mock_catalog_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ExamDatabase db;
  final SyncService syncService;
  final bool embedded;
  const DashboardScreen({
    super.key,
    required this.db,
    required this.syncService,
    this.embedded = false,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: embedded ? null : AppBar(title: const Text(appName)),
    body: StudyDataBuilder(
      db: db,
      builder: (context, summary) => NotebookHome(
        summary: summary,
        onDaily: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => WorkshopLevelScreen(
                db: db,
                subject: 'Günlük Mozaik',
                user: currentLearnerId(),
                daily: true,
              ),
            ),
          );
        },
        onDailyHistory: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => WorkshopHistoryScreen(db: db, daily: true),
          ),
        ),
        onWorkshop: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WorkshopScreen(db: db)),
        ),
        onMock: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MockCatalogScreen(db: db)),
        ),
        onMode: (mode) => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SubjectListScreen(
              db: db,
              syncService: syncService,
              initialMode: mode,
              fixedMode: true,
            ),
          ),
        ),
        onStart: summary.subjects.isEmpty
            ? null
            : () {
                final subjects = summary.subjects
                    .where(
                      (s) =>
                          hasFullStudyAccess(context) ||
                          demoSubjects.contains(s.name),
                    )
                    .toList();
                if (subjects.isEmpty) return;
                final subject = subjects.firstWhere(
                  (s) => s.due > 0,
                  orElse: () => subjects.first,
                );
                chooseStudy(
                  context,
                  db,
                  subject.name,
                  subject.due > 0 ? SessionType.review : SessionType.mockQuiz,
                );
              },
        onProgress: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => ProgressScreen(db: db))),
        onLibrary: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => StudyLibraryScreen(db: db))),
        onSync: () async {
          final result = await syncService.sync();
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(result)));
          }
        },
        onPilot: kDebugMode
            ? () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const PilotScreen()))
            : null,
      ),
    ),
  );
}

class NotebookHome extends StatelessWidget {
  final StudySummary summary;
  final ValueChanged<LearningMode> onMode;
  final VoidCallback? onStart, onPilot;
  final VoidCallback? onWorkshop, onMock;
  final VoidCallback? onDaily, onDailyHistory;
  final VoidCallback onProgress, onLibrary, onSync;
  const NotebookHome({
    super.key,
    required this.summary,
    required this.onMode,
    required this.onStart,
    required this.onProgress,
    required this.onLibrary,
    required this.onSync,
    this.onPilot,
    this.onWorkshop,
    this.onMock,
    this.onDaily,
    this.onDailyHistory,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    const months = [
      'OCAK',
      'ŞUBAT',
      'MART',
      'NİSAN',
      'MAYIS',
      'HAZİRAN',
      'TEMMUZ',
      'AĞUSTOS',
      'EYLÜL',
      'EKİM',
      'KASIM',
      'ARALIK',
    ];
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${now.day} ${months[now.month - 1]}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 2,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final title = Text(
                        'Bilgi, her gün\nbiraz daha.',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontSize: 30,
                        ),
                      );
                      final button = FilledButton(
                        onPressed: summary.dailyMosaicCompleted
                            ? onDailyHistory
                            : onDaily,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              summary.dailyMosaicCompleted
                                  ? Icons.check_circle_outline
                                  : Icons.auto_awesome_mosaic_outlined,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              summary.dailyMosaicCompleted
                                  ? 'Görev tamamlandı'
                                  : 'Günlük görevini tamamla',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                      if (MediaQuery.textScalerOf(context).scale(14) > 20 ||
                          constraints.maxWidth < 300) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [title, const SizedBox(height: 16), button],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: title),
                          const SizedBox(width: 12),
                          SizedBox(width: 132, child: button),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: colors.outlineVariant),
                        bottom: BorderSide(color: colors.outlineVariant),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_fire_department_outlined,
                          size: 22,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${summary.dailyMosaicStreak} günlük Mozaik serisi',
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                        Semantics(
                          label: 'Son yedi gündeki günlük Mozaik görevleri',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final day in summary.week)
                                Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Tooltip(
                                    message:
                                        '${day.date.day}.${day.date.month}: günlük Mozaik',
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(3),
                                        color:
                                            summary.dailyMosaicDays.contains(
                                              '${day.date.year}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}',
                                            )
                                            ? colors.primary
                                            : colors.surface,
                                        border: Border.all(
                                          color:
                                              summary.dailyMosaicDays.contains(
                                                '${day.date.year}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}',
                                              )
                                              ? colors.primary
                                              : colors.outlineVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (onWorkshop != null)
                    _WorkshopShortcut(
                      title: 'Mozaik Atölye',
                      subtitle: '20 soru · 4 çalışma biçimi · 3 seviye',
                      icon: Icons.auto_awesome_mosaic_outlined,
                      onTap: onWorkshop!,
                      featured: true,
                    ),
                  if (onMock != null) ...[
                    const SizedBox(height: 10),
                    _WorkshopShortcut(
                      title: 'Deneme atölyesi',
                      subtitle: 'Ders gruplarına göre bölüm denemeleri',
                      icon: Icons.assignment_outlined,
                      onTap: onMock!,
                    ),
                  ],
                  if (onDailyHistory != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: onDailyHistory,
                        icon: const Icon(Icons.history),
                        label: const Text('Günlük Mozaik puanlarım'),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Çalışma biçimin',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Container(width: 4, height: 14, color: colors.tertiary),
                      const SizedBox(width: 8),
                      Text(
                        '06 MOD',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = (constraints.maxWidth - 20) / 3;
                      var height = width;
                      for (final label in modeLabels) {
                        final painter = TextPainter(
                          text: TextSpan(
                            text: label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontSize: 12,
                              height: 1.3,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          textDirection: TextDirection.ltr,
                          textScaler: MediaQuery.textScalerOf(context),
                        )..layout(maxWidth: width - 8);
                        final required = painter.height + 76;
                        if (required > height) height = required;
                        painter.dispose();
                      }
                      return GridView.count(
                        key: const ValueKey('six-mode-grid'),
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: width / height,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          for (final mode in LearningMode.values)
                            _ModeTile(mode: mode, onTap: () => onMode(mode)),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 24),
                  Text('Günün küçük hedefi', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: StudyPercentage(
                          value: summary.todayAnswers / summary.dailyGoal,
                          label: 'Günlük hedef',
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        tooltip: 'Hedefimi düzenle',
                        onPressed: onProgress,
                        icon: const Icon(Icons.tune_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    summary.todayAnswers >= summary.dailyGoal
                        ? 'Bugünkü hedefine ulaştın. Güzel bir adım.'
                        : 'Kısa bir çalışma, kalıcı bir alışkanlık.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: onStart,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Bugünün çalışmasına başla',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                  if (onStart == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Çalışmaya başlamak için önce içerik eklenmeli.',
                      ),
                    ),
                  const SizedBox(height: 18),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.bookmarks_outlined,
                      color: colors.primary,
                    ),
                    title: const Text('Tekrar defterin'),
                    subtitle: Text(
                      '${summary.mistakes} tekrar gerektiren · ${summary.due} zamanı gelen',
                    ),
                    trailing: const Icon(Icons.arrow_forward, size: 18),
                    onTap: onLibrary,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: onSync,
                        icon: const Icon(Icons.sync, size: 16),
                        label: const Text('İçeriği güncelle'),
                      ),
                      if (onPilot != null)
                        TextButton(
                          onPressed: onPilot,
                          child: const Text('İçerik laboratuvarı'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const modeLabels = [
  'Çoktan\nseçmeli',
  'Doğru /\nyanlış',
  'Boşluk\ndoldurma',
  'Bilgi\nkartları',
  'Önce\nhatırla',
  'Karar\npusulası',
];

class _WorkshopShortcut extends StatelessWidget {
  const _WorkshopShortcut({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.featured = false,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), c = Theme.of(context).colorScheme;
    final demo = !hasFullStudyAccess(context, listen: true);
    final locked = !featured && demo;
    return Material(
      color: featured ? c.primaryContainer : c.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: featured ? Colors.transparent : c.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 27,
                color: featured ? c.onPrimaryContainer : c.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: t.textTheme.bodySmall),
                    if (featured && demo) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Ücretsiz konuları keşfet',
                        style: t.textTheme.labelSmall?.copyWith(
                          color: c.primary,
                        ),
                      ),
                    ],
                    if (locked) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Premium',
                        style: t.textTheme.labelSmall?.copyWith(
                          color: c.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                locked
                    ? Icons.lock_outline_rounded
                    : Icons.arrow_forward_rounded,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final LearningMode mode;
  final VoidCallback onTap;
  const _ModeTile({required this.mode, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final palette = Theme.of(context).extension<ModeTilePalette>();
    return Semantics(
      button: true,
      label: mode.title,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: palette == null
              ? c.surfaceContainerLow
              : palette.colors[mode.index % palette.colors.length],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: c.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ModeSymbol(mode: mode, color: c.onSurface),
                  const SizedBox(height: 10),
                  Text(
                    modeLabels[mode.index],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
