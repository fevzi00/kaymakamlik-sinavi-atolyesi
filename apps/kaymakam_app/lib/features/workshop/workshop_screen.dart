import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:learning_progress/learning_progress.dart';

import '../../core/study_data_builder.dart';
import '../../core/demo_catalog.dart';
import '../session/session_screen.dart';
import '../session/session_result_screen.dart';
import 'workshop_store.dart';
import '../membership/study_access.dart';

class WorkshopScreen extends StatelessWidget {
  final ExamDatabase db;
  const WorkshopScreen({super.key, required this.db});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mozaik Atölye'),
      actions: [
        IconButton(
          tooltip: 'Puan geçmişim',
          icon: const Icon(Icons.history_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WorkshopHistoryScreen(db: db)),
          ),
        ),
      ],
    ),
    body: StudyDataBuilder(
      db: db,
      builder: (context, summary) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Parçaları birleştir,\nbilgini tamamla.',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 16),
          const Text(
            'Konunu ve seviyeni seç. 6 çoktan seçmeli, 6 doğru / yanlış, 6 boşluk doldurma ve 2 Karar Pusulası sorusuyla çalış. Puanların kişisel gelişim günlüğünde biriksin.',
          ),
          const SizedBox(height: 24),
          if (summary.subjects.isEmpty)
            const Text('Konu içerikleri eklendiğinde burada görünecek.'),
          for (final subject in summary.subjects)
            Card(
              child: ListTile(
                title: Text(subject.name),
                subtitle: Text(
                  isFreeWorkshop(subject.name)
                      ? 'Ücretsiz · Temel, Gelişen ve İleri'
                      : 'Temel · Gelişen · İleri',
                ),
                trailing: hasWorkshopAccess(context, subject.name, listen: true)
                    ? const Icon(Icons.arrow_forward_rounded)
                    : const PremiumBadge(),
                onTap: () async {
                  if (!hasWorkshopAccess(context, subject.name) &&
                      !await requireFullStudyAccess(
                        context,
                        'Bu Mozaik Atölye',
                      )) {
                    return;
                  }
                  if (!context.mounted) return;
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkshopLevelScreen(
                        db: db,
                        subject: subject.name,
                        user: currentLearnerId(),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}

class WorkshopLevelScreen extends StatefulWidget {
  final ExamDatabase db;
  final String subject, user;
  final bool daily;
  const WorkshopLevelScreen({
    super.key,
    required this.db,
    required this.subject,
    required this.user,
    this.daily = false,
  });
  @override
  State<WorkshopLevelScreen> createState() => _WorkshopLevelScreenState();
}

class _WorkshopLevelScreenState extends State<WorkshopLevelScreen> {
  late Future<List<SessionTask>> pool = load();
  bool busy = false;
  @override
  void initState() {
    super.initState();
    if (widget.daily) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final items = await pool;
          if (mounted) await start(items, WorkshopLevel.easy);
        } catch (_) {
          /* FutureBuilder shows the retry action. */
        }
      });
    }
  }

  Future<List<SessionTask>> load() => SessionBuilder(widget.db).buildSession(
    type: SessionType.mockQuiz,
    subjectId: widget.daily ? null : widget.subject,
    userId: widget.user,
    limit: 2147483647,
  );

  Future<void> start(List<SessionTask> pool, WorkshopLevel level) async {
    if (busy || currentLearnerId() != widget.user) return;
    if (!hasWorkshopAccess(context, widget.subject, daily: widget.daily)) {
      final unlocked = await requireFullStudyAccess(
        context,
        'Bu Mozaik Atölye',
      );
      if (!mounted) return;
      if (!unlocked) return;
    }
    setState(() => busy = true);
    try {
      if (widget.daily &&
          (await StudySummaryRepository(widget.db).load(widget.user))
              .dailyMosaicCompleted) {
        if (mounted) Navigator.pop(context);
        return;
      }
      if (!mounted) return;
      final tasks = buildWorkshop(pool, widget.daily ? null : level);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (routeContext) => SessionScreen(
            tasks: tasks,
            demoEligible: isFreeWorkshop(widget.subject, daily: widget.daily),
            userId: widget.user,
            moduleType: 'workshop',
            subject: widget.subject,
            sessionTitle: widget.daily
                ? 'Günlük Mozaik'
                : 'Mozaik Atölye · ${level.title}',
            onCheckpoint: (events) async {
              if (currentLearnerId() != widget.user) {
                throw StateError('Account changed');
              }
              await ProgressRepository(widget.db).processEvents(events);
            },
            onComplete: (events) async {
              if (currentLearnerId() != widget.user) {
                throw StateError('Account changed');
              }
              bool awarded = false;
              await widget.db.transaction(() async {
                await ProgressRepository(widget.db).processEvents(events);
                awarded = await WorkshopStore(
                  widget.db,
                  widget.user,
                ).save(widget.subject, level, events, daily: widget.daily);
              });
              final dailySummary = widget.daily
                  ? await StudySummaryRepository(widget.db).load(widget.user)
                  : null;
              if (!routeContext.mounted || currentLearnerId() != widget.user) {
                return;
              }
              Navigator.pushReplacement(
                routeContext,
                MaterialPageRoute(
                  builder: (_) => SessionResultScreen(
                    events: events,
                    tasks: tasks,
                    subject: widget.subject,
                    workshopScore: workshopPoints(events, level),
                    workshopLevel: widget.daily ? 'Günlük görev' : level.title,
                    dailyStreak: widget.daily && awarded
                        ? dailySummary!.dailyMosaicStreak
                        : null,
                    onHistory: (context) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WorkshopHistoryScreen(
                          db: widget.db,
                          daily: widget.daily,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Atölye açılamadı. Yeniden dene.')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      !hasWorkshopAccess(
        context,
        widget.subject,
        daily: widget.daily,
        listen: true,
      )
      ? LockedStudyScreen(
          feature: widget.daily ? 'Günlük Mozaik' : 'Mozaik Atölye',
          onRetry: () async {
            if (widget.daily) {
              await start(await pool, WorkshopLevel.easy);
            } else if (mounted) {
              setState(() {});
            }
          },
        )
      : Scaffold(
          appBar: AppBar(
            title: Text(widget.daily ? 'Günlük Mozaik' : 'Seviyeni seç'),
          ),
          body: FutureBuilder<List<SessionTask>>(
            future: pool,
            builder: (context, snapshot) {
              if (currentLearnerId() != widget.user) {
                return const Center(
                  child: Text('Hesap değişti. Konunu yeniden seç.'),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: () => setState(() => pool = load()),
                    child: const Text('Yüklenemedi · yeniden dene'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data!;
              if (widget.daily) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome_mosaic_outlined,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Tüm derslerden rastgele 20 soru. Tamamla, günlük puanını ve serini kazan.',
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: busy
                              ? null
                              : () => start(items, WorkshopLevel.easy),
                          child: const Text('Günlük göreve başla'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    widget.subject,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '20 soru · 6 çoktan seçmeli · 6 doğru / yanlış · 6 boşluk doldurma · 2 Karar Pusulası. Sorular karışık sırayla gelir.',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Her cevap 5 puan, doğru cevap +5 puan. Seviye çarpanı: 1 / 2 / 3.',
                  ),
                  const SizedBox(height: 24),
                  for (final level in WorkshopLevel.values)
                    Builder(
                      builder: (context) {
                        final missing = workshopMissing(items, level);
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(20),
                            title: Text(
                              '${level.value.toString().padLeft(2, '0')} · ${level.title}',
                            ),
                            subtitle: Text(
                              '${level.description}\n${missing.isEmpty ? "20 soru hazır · başlamak için dokun" : "Yeterli soru yok: ${missing.map((m) => m.title).join(', ')}"}',
                            ),
                            trailing: Icon(
                              missing.isEmpty
                                  ? Icons.arrow_forward_rounded
                                  : Icons.hourglass_empty_rounded,
                            ),
                            onTap: busy || missing.isNotEmpty
                                ? null
                                : () => start(items, level),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 16),
                  if (items.any((t) => t.difficulty == null))
                    const Text(
                      'Seviyesi henüz belirlenmemiş içerikler bu atölyelere alınmaz. İçerikler sınıflandırıldıkça seviyeler açılır.',
                    ),
                ],
              );
            },
          ),
        );
}

class WorkshopHistoryScreen extends StatefulWidget {
  final ExamDatabase db;
  final bool daily;
  const WorkshopHistoryScreen({
    super.key,
    required this.db,
    this.daily = false,
  });
  @override
  State<WorkshopHistoryScreen> createState() => _WorkshopHistoryScreenState();
}

class _WorkshopHistoryScreenState extends State<WorkshopHistoryScreen> {
  late final String user = currentLearnerId();
  late Future<List<WorkshopRecord>> records = WorkshopStore(
    widget.db,
    user,
  ).history(daily: widget.daily);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.daily ? 'Günlük Mozaik puanları' : 'Mozaik Atölye puanları',
      ),
    ),
    body: FutureBuilder<List<WorkshopRecord>>(
      future: records,
      builder: (context, snapshot) {
        if (user != currentLearnerId()) {
          return const Center(
            child: Text('Hesap değişti. Bu ekranı yeniden aç.'),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(
                () => records = WorkshopStore(
                  widget.db,
                  user,
                ).history(daily: widget.daily),
              ),
              child: const Text('Yüklenemedi · yeniden dene'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final rows = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Kendi gelişim günlüğün.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            const Text(
              'En yeni çalışma üstte. Bu puanlar bir sıralama ya da sınav başarı ölçümü değildir. Bu cihazda, kullandığın hesaba bağlı saklanır.',
            ),
            const SizedBox(height: 24),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Wrap(
                  spacing: 28,
                  runSpacing: 16,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rows.fold<int>(0, (sum, r) => sum + r.points)}',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const Text('Toplam puan'),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rows.length}',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const Text('Tamamlanan çalışma'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (rows.isEmpty)
              const Text(
                'İlk Mozaik Atölye tamamlandığında puanın burada görünecek.',
              )
            else
              for (final record in rows)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          widget.daily
                              ? Icons.wb_sunny_outlined
                              : Icons.auto_awesome_mosaic_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.subject,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${record.date.day.toString().padLeft(2, '0')}.${record.date.month.toString().padLeft(2, '0')}.${record.date.year} · ${widget.daily ? "Günlük görev" : record.level.title}',
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '+${record.points} puan',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    ),
  );
}
