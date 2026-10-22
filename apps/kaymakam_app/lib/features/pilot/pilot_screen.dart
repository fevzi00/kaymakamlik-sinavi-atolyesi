import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../session/widgets/task_mcq_widget.dart';
import '../session/widgets/task_tf_widget.dart';
import '../session/widgets/task_fill_blank_widget.dart';
import '../session/widgets/task_flashcard_widget.dart';
import 'pilot_content.dart';
import 'pilot_review_store.dart';

/// No database, sync service or learning repository: the pilot cannot record progress.
class PilotScreen extends StatefulWidget {
  const PilotScreen({super.key});
  @override
  State<PilotScreen> createState() => _PilotScreenState();
}

class _PilotScreenState extends State<PilotScreen> {
  List<PilotQuestion>? _questions;
  String? _error;
  int _index = 0;
  bool _answered = false;
  bool _mayLeave = false;
  final _reviews = <String, PilotReview>{};
  final _store = PilotReviewStore();
  Future<bool> _lastSave = Future.value(true);
  String _saveStatus = 'Yerel notlar açılıyor…';
  int _saveRevision = 0;
  bool _saveFailed = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final raw = await rootBundle.loadString(pilotAssetPath);
      final questions = parsePilot(raw);
      final saved = await _store.load(questions);
      if (mounted) {
        setState(() {
          _questions = questions;
          _index = saved.index;
          _reviews.addAll(saved.reviews);
          _saveStatus = 'Notlar bu cihazda saklanıyor';
        });
      }
    } catch (error, stack) {
      debugPrint('Pilot load failed ($pilotAssetPath): $error\n$stack');
      if (mounted) {
        setState(
          () => _error =
              'Pilot içerik yüklenemedi. Yeniden dene.\nTeknik ayrıntı: $error',
        );
      }
    }
  }

  void _save() {
    final questions = _questions;
    if (questions == null) return;
    final revision = ++_saveRevision;
    setState(() {
      _saveStatus = 'Kaydediliyor…';
      _saveFailed = false;
    });
    _lastSave = _store
        .save(questions, _index, _reviews)
        .then(
          (_) {
            if (mounted && revision == _saveRevision) {
              setState(() => _saveStatus = 'Notlar bu cihazda kaydedildi');
            }
            return true;
          },
          onError: (Object error, StackTrace stack) {
            debugPrint('Pilot review save failed: $error\n$stack');
            if (mounted && revision == _saveRevision) {
              setState(() {
                _saveFailed = true;
                _saveStatus = 'Kayıt başarısız — raporunu kopyala';
              });
            }
            return false;
          },
        );
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    if (_questions != null) _save();
    final saved = await _lastSave;
    if (!mounted) return;
    if (!saved) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Son değişiklik kaydedilemedi'),
          content: const Text(
            'Kaydedilemeyen değişiklikler çıkışta kaybolabilir. Önce raporu kopyalayabilir veya kaydı yeniden deneyebilirsin.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Testte kal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Notları bırak ve çık'),
            ),
          ],
        ),
      );
      if (leave != true || !mounted) {
        _leaving = false;
        return;
      }
    }
    setState(() => _mayLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _report() async {
    final report = pilotReport(_questions!, _reviews);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pilot inceleme raporu'),
        content: SingleChildScrollView(child: SelectableText(report)),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                await Clipboard.setData(ClipboardData(text: report));
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Rapor kopyalandı. Bir dosyaya veya sohbete yapıştır.',
                      ),
                    ),
                  );
                }
              } catch (_) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Kopyalanamadı; metni seçip elle kopyala.'),
                    ),
                  );
                }
              }
            },
            child: const Text('JSON raporu kopyala'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  Widget _exercise(PilotQuestion q) {
    final task = q.task;
    void answer(Object _) => setState(() => _answered = true);
    return switch (task) {
      TaskSingleChoice() => TaskMCQWidget(task: task, onAnswer: answer),
      TaskTrueFalse() => TaskTFWidget(task: task, onAnswer: answer),
      TaskFillBlank() => TaskFillBlankWidget(
        task: task,
        options: q.options,
        onAnswer: answer,
      ),
      TaskFlashcard() => TaskFlashcardWidget(task: task, onAnswer: answer),
      _ => const Text('Bu pilot türü desteklenmiyor.'),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const Scaffold(
        body: Center(
          child: Text('Yalnızca geliştirme sürümünde kullanılabilir.'),
        ),
      );
    }
    final questions = _questions;
    return PopScope(
      canPop: _mayLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('İçerik test alanı'),
          actions: [
            IconButton(
              tooltip: 'Raporu dışa aktar',
              onPressed: questions == null ? null : _report,
              icon: const Icon(Icons.ios_share),
            ),
          ],
        ),
        body: questions == null
            ? Center(
                child: _error == null
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Yeniden dene'),
                          ),
                          TextButton(
                            onPressed: () async {
                              try {
                                final raw = await _store.recoveryData();
                                if (raw == null) {
                                  throw StateError('Kurtarılacak kayıt yok.');
                                }
                                await Clipboard.setData(
                                  ClipboardData(text: raw),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Ham inceleme kaydı kopyalandı. Güvenli bir dosyaya yapıştır.',
                                      ),
                                    ),
                                  );
                                }
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Kurtarma başarısız: $error',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            child: const Text(
                              'Kayıtlı notları kurtarmak için kopyala',
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text(
                                    'Pilot notlarını kalıcı sil?',
                                  ),
                                  content: const Text(
                                    'Yalnız bu cihazdaki pilot inceleme notları ve konumu silinir. Önce kurtarma kopyasını al. Normal çalışma verilerine dokunulmaz.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, false),
                                      child: const Text('Vazgeç'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, true),
                                      child: const Text('Kalıcı sil'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed != true || !mounted) return;
                              try {
                                await _store.clear();
                                if (mounted) await _load();
                              } catch (error) {
                                if (mounted) {
                                  setState(
                                    () =>
                                        _error = 'Kayıt temizlenemedi: $error',
                                  );
                                }
                              }
                            },
                            child: const Text('Pilot notlarını sıfırla'),
                          ),
                        ],
                      ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'GELİŞTİRME PİLOTU · Yayınlanmamış taslak\nİkinci kaynak kontrolü bekliyor. Yanıtlar çalışma istatistiklerini etkilemez. Notlar ve kaldığın soru bu cihazda saklanır; uygulama verileri silinirse kaybolur. Raporunu ayrıca yedekle.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(_saveStatus, key: const ValueKey('pilot-save-status')),
                  if (_saveFailed)
                    TextButton(
                      onPressed: _save,
                      child: const Text('Kaydı yeniden dene'),
                    ),
                  Text(
                    'Soru ${_index + 1} / ${questions.length} · Madde ${questions[_index].article}',
                  ),
                  LinearProgressIndicator(
                    value: (_index + 1) / questions.length,
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<int>(
                    value: _index,
                    isExpanded: true,
                    items: [
                      for (var i = 0; i < questions.length; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(
                            'Soru ${i + 1} · Madde ${questions[i].article}'
                            '${(_reviews[questions[i].id]?.issues.isNotEmpty ?? false) ? ' · İşaretli' : ''}',
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _index = value;
                        _answered = false;
                      });
                      _save();
                    },
                  ),
                  KeyedSubtree(
                    key: ValueKey(_index),
                    child: _exercise(questions[_index]),
                  ),
                  if (_answered)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Beklenen yanıt: ${questions[_index].answer}'),
                            const SizedBox(height: 8),
                            Text(questions[_index].explanation),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  const Text(
                    'İçerik incelemesi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final issue in [
                        'Hatalı',
                        'Belirsiz',
                        'Açıklama yetersiz',
                      ])
                        FilterChip(
                          label: Text(issue),
                          selected:
                              _reviews[questions[_index].id]?.issues.contains(
                                issue,
                              ) ??
                              false,
                          onSelected: (value) {
                            setState(() {
                              final review = _reviews.putIfAbsent(
                                questions[_index].id,
                                PilotReview.new,
                              );
                              if (value) {
                                review.issues.add(issue);
                              } else {
                                review.issues.remove(issue);
                              }
                            });
                            _save();
                          },
                        ),
                    ],
                  ),
                  TextFormField(
                    key: ValueKey('note-$_index'),
                    initialValue: _reviews[questions[_index].id]?.note ?? '',
                    maxLines: 3,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'İnceleme notu',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _reviews
                              .putIfAbsent(
                                questions[_index].id,
                                PilotReview.new,
                              )
                              .note =
                          value;
                      _save();
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _index == 0
                              ? null
                              : () {
                                  setState(() {
                                    _index--;
                                    _answered = false;
                                  });
                                  _save();
                                },
                          child: const Text('Önceki'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _index == questions.length - 1
                              ? _report
                              : () {
                                  setState(() {
                                    _index++;
                                    _answered = false;
                                  });
                                  _save();
                                },
                          child: Text(
                            _index == questions.length - 1
                                ? 'Raporu gör'
                                : 'Sonraki',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Kaynak: Anayasa Mahkemesi, Anayasa m.1–11. Soruyu yeniden açmak yanıt denemesini sıfırlar; inceleme notun bu ekranda korunur.',
                  ),
                ],
              ),
      ),
    );
  }
}
