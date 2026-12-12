import 'dart:async';

import '../settings/official_sources_screen.dart';

import 'package:core/core.dart';
import 'package:study_ui/study_ui.dart' show MockQuestionSheet;
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';

import '../../theme/study_percentage.dart';

import 'package:learning_engine/learning_engine.dart';

import '../../core/learner_identity.dart';
import 'mock_builder.dart';
import 'mock_store.dart';
import 'prepared_mocks.dart';
import '../membership/study_access.dart';

class MockExamScreen extends StatefulWidget {
  final ExamDatabase db;
  final MockBlueprint blueprint;
  final int? preparedExamNumber;
  const MockExamScreen({
    super.key,
    required this.db,
    required this.blueprint,
    this.preparedExamNumber,
  });
  @override
  State<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends State<MockExamScreen> {
  MockBlueprint get blueprint => widget.preparedExamNumber == null
      ? widget.blueprint
      : preparedMockBlueprint(widget.preparedExamNumber!);
  bool get canAccess =>
      hasFullStudyAccess(context) ||
      (widget.preparedExamNumber != null &&
          isFreePreparedMock(widget.preparedExamNumber!));
  List<SessionTask>? tasks;
  List<int?> answers = [];
  final flags = <int>{};
  final watch = Stopwatch();
  final id = DateTime.now().microsecondsSinceEpoch.toString();
  late final owner = LearnerIdentity.current;
  Timer? timer;
  int index = 0;
  bool finished = false, saving = false, leaving = false;
  bool loading = false;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (loading || !canAccess) return;
    loading = true;
    setState(() => error = null);
    try {
      final loaded = widget.preparedExamNumber == null
          ? await buildMock(widget.db, blueprint)
          : await buildPreparedMock(widget.db, widget.preparedExamNumber!);
      if (!mounted) return;
      setState(() {
        tasks = loaded;
        answers = List.filled(loaded.length, null);
      });
      watch.start();
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && !finished) setState(() {});
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Bu dağılım için yeterli kullanılabilir soru bulunamadı veya içerik okunamadı.',
        );
      }
    } finally {
      loading = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (tasks == null && error == null && !loading && canAccess) {
      unawaited(load());
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    watch.stop();
    super.dispose();
  }

  Future<void> finish() async {
    if (saving || finished) return;
    final blank = answers.where((a) => a == null).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Denemeyi bitir?'),
        content: Text(
          '$blank soru boş. Bitirdikten sonra cevaplar değiştirilemez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Devam et'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Bitir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => saving = true);
    watch.stop();
    final score = gradeMock(tasks!, answers);
    try {
      await MockStore(widget.db, owner).save(id, {
        'title': blueprint.title,
        'blueprint': blueprint.id,
        'date': DateTime.now().toIso8601String(),
        'total': tasks!.length,
        'correct': score.correct,
        'wrong': score.wrong,
        'blank': score.blank,
        'seconds': watch.elapsed.inSeconds,
      });
      if (!mounted) return;
      timer?.cancel();
      setState(() {
        finished = true;
        saving = false;
        index = 0;
      });
    } catch (_) {
      watch.start();
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sonuç kaydedilemedi. Cevapların burada korunuyor; tekrar bitirmeyi dene.',
          ),
        ),
      );
    }
  }

  Future<void> leave() async {
    if (saving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Denemeden çık?'),
        content: const Text('Bitmemiş denemenin cevapları kaydedilmez.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Devam et'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Çık'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => leaving = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final full = hasFullStudyAccess(context, listen: true);
    final free =
        widget.preparedExamNumber != null &&
        isFreePreparedMock(widget.preparedExamNumber!);
    if (!full && !free) {
      return LockedStudyScreen(
        feature: widget.preparedExamNumber == null
            ? 'Bölüm denemeleri'
            : blueprint.title,
        onRetry: load,
      );
    }
    final entry = tasks?[index];
    final question = entry?.task as TaskSingleChoice?;
    final score = finished ? gradeMock(tasks!, answers) : null;
    return PopScope(
      canPop: finished || tasks == null || leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(blueprint.title),
          actions: [
            OfficialSourcesButton(
              task: tasks == null || tasks!.isEmpty ? null : tasks![index],
            ),
          ],
        ),
        body: error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error!),
                      TextButton(
                        onPressed: load,
                        child: const Text('Tekrar dene'),
                      ),
                    ],
                  ),
                ),
              )
            : question == null
            ? const Center(child: CircularProgressIndicator())
            : MockQuestionSheet(
                compactNavigation: widget.preparedExamNumber != null,
                tasks: tasks!,
                answers: answers,
                flags: flags,
                index: index,
                finished: finished,
                saving: saving,
                onIndex: (value) => setState(() => index = value),
                onAnswer: (value) => setState(() => answers[index] = value),
                onFlag: () => setState(() {
                  if (!flags.add(index)) flags.remove(index);
                }),
                onFinish: finish,
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (finished)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Deneme tamamlandı',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              Text(
                                '${score!.correct} doğru · ${score.wrong} yanlış · ${score.blank} boş',
                              ),
                              Text(
                                'Başarı: %${(100 * score.correct / tasks!.length).round()} · ${watch.elapsed.inMinutes} dk ${watch.elapsed.inSeconds % 60} sn',
                              ),
                              const Text(
                                'Sonucun deneme geçmişine kaydedildi. Aşağıda cevaplarını inceleyebilirsin.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!finished)
                      Text(
                        '${studyPercentage(answers.where((a) => a != null).length / tasks!.length)} tamamlandı · ${watch.elapsed.inMinutes} dk ${watch.elapsed.inSeconds % 60} sn',
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class MockHistoryScreen extends StatefulWidget {
  final ExamDatabase db;
  const MockHistoryScreen({super.key, required this.db});
  @override
  State<MockHistoryScreen> createState() => _MockHistoryScreenState();
}

class _MockHistoryScreenState extends State<MockHistoryScreen> {
  late final history = MockStore(widget.db, LearnerIdentity.current).history();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Deneme geçmişi')),
    body: FutureBuilder(
      future: history,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Geçmiş okunamadı.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Tamamladığın denemeler burada görünecek.'),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final result in snapshot.data!)
              Card(
                child: ListTile(
                  title: Text(result['title'] as String),
                  subtitle: Text(
                    '${DateTime.parse(result['date']).toLocal().toString().substring(0, 16)}\n'
                    '${result['correct']} doğru · ${result['wrong']} yanlış · ${result['blank']} boş',
                  ),
                  trailing: Text(
                    '%${(100 * result['correct'] / result['total']).round()}',
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
