import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:question_engine/question_engine.dart';
import 'package:exam_engine/exam_engine.dart';

import 'widgets/active_learning_widget.dart';
import 'task_reference.dart';
import '../study_percentage.dart';
import '../mode_symbol.dart';

import 'widgets/task_mcq_widget.dart';
import 'widgets/task_tf_widget.dart';
import 'widgets/task_flashcard_widget.dart';
import 'widgets/task_matching_widget.dart';
import 'widgets/task_fill_blank_widget.dart';

class StudySessionScreen extends StatefulWidget {
  final List<SessionTask> tasks;
  final String userId;
  final String moduleType;
  final LearningMode? learningMode;
  final String? subject;
  final String? sessionTitle;
  final Future<void> Function(List<LearningEvent>) onComplete;
  final List<LearningEvent> initialEvents;
  final Future<void> Function(List<LearningEvent>)? onCheckpoint;
  final Future<void> Function(String, bool)? onBookmark;
  final Set<String> bookmarkedIds;
  final Widget Function(SessionTask) sourceButton;

  const StudySessionScreen({
    super.key,
    required this.tasks,
    required this.userId,
    required this.moduleType,
    required this.onComplete,
    this.learningMode,
    this.subject,
    this.sessionTitle,
    this.initialEvents = const [],
    this.onCheckpoint,
    this.onBookmark,
    this.bookmarkedIds = const {},
    required this.sourceButton,
  });

  // Apps retain their own live entitlement guard while keeping session state.
  Widget? accessBlock(BuildContext context) => null;

  @override
  State<StudySessionScreen> createState() => _StudySessionScreenState();
}

class _StudySessionScreenState extends State<StudySessionScreen> {
  LearningMode? modeFor(int index) {
    final name = widget.tasks[index].presentationMode;
    return name == null
        ? widget.learningMode
        : LearningMode.values.byName(name);
  }

  late ModuleSession _session;
  late PageController _pageController;
  _AnswerFeedback? _feedback;
  bool _saving = false;
  bool _completed = false;
  bool _moving = false;
  String? _saveError;
  late Set<String> _bookmarks;
  bool _bookmarkSaving = false;

  @override
  void initState() {
    super.initState();
    _bookmarks = Set.of(widget.bookmarkedIds);
    _pageController = PageController(
      initialPage: widget.initialEvents.length < widget.tasks.length
          ? widget.initialEvents.length
          : 0,
    );
    _session = ModuleSession(
      userId: widget.userId,
      moduleType: widget.moduleType,
      tasks: widget.tasks,
      initialEvents: widget.initialEvents,
      // Completion is acknowledged by the learner after they have seen the
      // final answer feedback, not immediately when they tap an option.
      onComplete: null,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleAnswer(
    dynamic answer,
    Evaluator evaluator, {
    String? decisionFeedback,
  }) async {
    if (_feedback != null || _saving || _moving || _session.state.isCompleted) {
      return;
    }
    final sessionTask = _session.state.currentTask!;
    final task = sessionTask.task;
    final score = evaluator.evaluate(task, answer);
    _session.answerTask(answer, evaluator);
    setState(
      () => _feedback = _AnswerFeedback(
        isCorrect: score >= 1,
        explanation: [
          ?decisionFeedback,
          taskReference(sessionTask),
        ].join('\n\n'),
      ),
    );
    FocusScope.of(context).unfocus();
    await _checkpoint();
  }

  Future<bool> _checkpoint() async {
    if (widget.onCheckpoint == null) return true;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.onCheckpoint!(_session.state.events);
      return true;
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _saveError = 'Cevabın kaydedilemedi. Devam et ile yeniden dene.',
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _continueAfterFeedback() async {
    if (_saving || _moving || _completed) return;
    setState(() => _moving = true);
    if (!await _checkpoint() || !mounted) {
      if (mounted) setState(() => _moving = false);
      return;
    }
    final isComplete = _session.state.isCompleted;
    if (isComplete) {
      setState(() {
        _saving = true;
        _saveError = null;
      });
      try {
        await widget.onComplete(_session.state.events);
        _completed = true;
      } catch (_) {
        if (mounted) {
          setState(
            () => _saveError = 'Kaydedilemedi. Devam et ile yeniden dene.',
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _saving = false;
            _moving = false;
          });
        }
      }
    } else if (_pageController.hasClients) {
      setState(() {
        _feedback = null;
        _moving = true;
      });
      await _pageController.nextPage(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
      );
      if (mounted) setState(() => _moving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocked = widget.accessBlock(context);
    if (blocked != null) return blocked;
    final state = _session.state;

    if (state.tasks.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Bu oturumda soru bulunmuyor.')),
      );
    }

    if (state.isCompleted && _feedback == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Oturum tamamlandı')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Cevapların kayıtlı. Sonuçlarını görüntüleyebilirsin.',
              ),
              if (_saveError != null) Text(_saveError!),
              ElevatedButton(
                onPressed: _saving ? null : _continueAfterFeedback,
                child: const Text('Sonuçları göster'),
              ),
            ],
          ),
        ),
      );
    }
    final visibleIndex = _feedback == null
        ? state.currentIndex
        : state.currentIndex - 1;
    final taskId = widget.tasks[visibleIndex].id;
    final activeMode = modeFor(visibleIndex);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.sessionTitle ?? activeMode?.title ?? 'Oturum',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          actions: [
            widget.sourceButton(state.tasks[visibleIndex]),
            if (widget.onBookmark != null)
              IconButton(
                tooltip: _bookmarks.contains(taskId)
                    ? 'İşareti kaldır'
                    : 'Soruyu işaretle',
                icon: Icon(
                  _bookmarks.contains(taskId)
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                ),
                onPressed: _bookmarkSaving
                    ? null
                    : () async {
                        final selected = !_bookmarks.contains(taskId);
                        setState(() => _bookmarkSaving = true);
                        try {
                          await widget.onBookmark!(taskId, selected);
                          if (mounted) {
                            setState(() {
                              if (selected) {
                                _bookmarks.add(taskId);
                              } else {
                                _bookmarks.remove(taskId);
                              }
                            });
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'İşaret kaydedilemedi. Yeniden dene.',
                                ),
                              ),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => _bookmarkSaving = false);
                        }
                      },
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (activeMode case final mode?) ...[
                          ModeSymbol(
                            mode: mode,
                            size: 24,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Text(
                            widget.sessionTitle == null
                                ? widget.subject ?? 'Çalışma'
                                : '${widget.subject ?? "Çalışma"} · ${activeMode?.title ?? "Etkinlik"}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Text(
                          studyPercentage(
                            state.currentIndex / state.tasks.length,
                          ),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: state.currentIndex / state.tasks.length,
                      minHeight: 3,
                      semanticsLabel:
                          'Tamamlanan sorular: ${studyPercentage(state.currentIndex / state.tasks.length)}',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AbsorbPointer(
                  absorbing: _feedback != null || _moving,
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(), // user shouldn't swipe manually
                    itemCount: widget.tasks.length,
                    itemBuilder: (context, index) {
                      final taskData = widget.tasks[index].task;
                      final itemMode = modeFor(index);

                      return SingleChildScrollView(
                        key: ValueKey('$index:${widget.tasks[index].id}'),
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: itemMode == LearningMode.recall
                            ? RecallWidget(
                                key: ValueKey(widget.tasks[index].id),
                                task: taskData,
                                onAnswer: (value) =>
                                    _handleAnswer(value, RecallEvaluator()),
                              )
                            : itemMode == LearningMode.compass
                            ? CompassWidget(
                                key: ValueKey(widget.tasks[index].id),
                                task: taskData as TaskSingleChoice,
                                onAnswer: (value, confidence) => _handleAnswer(
                                  value,
                                  SingleChoiceEvaluator(),
                                  decisionFeedback: compassFeedback(
                                    value == taskData.correct_index,
                                    confidence,
                                  ),
                                ),
                              )
                            : taskData.map(
                                singleChoice: (t) => TaskMCQWidget(
                                  task: t,
                                  onAnswer: (idx) => _handleAnswer(
                                    idx,
                                    SingleChoiceEvaluator(),
                                  ),
                                ),
                                trueFalse: (t) => TaskTFWidget(
                                  task: t,
                                  onAnswer: (val) =>
                                      _handleAnswer(val, TrueFalseEvaluator()),
                                ),
                                matching: (t) => TaskMatchingWidget(
                                  task: t,
                                  onAnswer: (pairs) =>
                                      _handleAnswer(pairs, MatchingEvaluator()),
                                ),
                                fillBlank: (t) => TaskFillBlankWidget(
                                  task: t,
                                  options: widget.tasks[index].blankOptions,
                                  onAnswer: (text) =>
                                      _handleAnswer(text, FillBlankEvaluator()),
                                ),
                                flashcard: (t) => TaskFlashcardWidget(
                                  task: t,
                                  onAnswer: (score) => _handleAnswer(
                                    score,
                                    FlashcardEvaluator(),
                                  ),
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),
              if (_feedback != null)
                _FeedbackCard(
                  feedback: _feedback!,
                  selfRated:
                      activeMode == LearningMode.recall ||
                      activeMode == LearningMode.flashcard,
                  saving: _saving,
                  error: _saveError,
                  onContinue: _saving || _moving || _completed
                      ? null
                      : _continueAfterFeedback,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerFeedback {
  final bool isCorrect;
  final String? explanation;
  const _AnswerFeedback({required this.isCorrect, this.explanation});
}

class _FeedbackCard extends StatelessWidget {
  final _AnswerFeedback feedback;
  final bool selfRated;
  final bool saving;
  final String? error;
  final VoidCallback? onContinue;
  const _FeedbackCard({
    required this.feedback,
    required this.onContinue,
    this.selfRated = false,
    this.saving = false,
    this.error,
  });
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final color = selfRated || feedback.isCorrect ? c.primary : c.error;
    return Container(
      key: const ValueKey('answer-feedback'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        border: Border(top: BorderSide(color: c.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        Icon(
                          selfRated
                              ? Icons.auto_stories_outlined
                              : feedback.isCorrect
                              ? Icons.check_circle_outline
                              : Icons.info_outline,
                          color: color,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selfRated
                                ? (feedback.isCorrect
                                      ? 'Hatırladım olarak işaretledin'
                                      : 'Tekrar edeceğim olarak işaretledin')
                                : (feedback.isCorrect
                                      ? 'Doğru cevap!'
                                      : 'Henüz değil'),
                            style: t.textTheme.titleSmall?.copyWith(
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (feedback.explanation case final explanation?) ...[
                    const SizedBox(height: 10),
                    Text(explanation, style: t.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error!,
                  style: t.textTheme.bodySmall?.copyWith(color: c.error),
                ),
              ),
            ),
          FilledButton.icon(
            onPressed: onContinue,
            icon: saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    error == null
                        ? Icons.arrow_forward_rounded
                        : Icons.refresh_rounded,
                    size: 18,
                  ),
            label: Text(saving ? 'Kaydediliyor…' : 'Devam et'),
          ),
        ],
      ),
    );
  }
}
