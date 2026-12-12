import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';

import '../../core/study_data_builder.dart';
import '../../core/study_library.dart';
import '../../core/study_session_store.dart';
import '../session/study_launcher.dart';

class StudyLibraryScreen extends StatefulWidget {
  final ExamDatabase db;
  final bool initiallyBookmarks;
  final bool embedded;
  const StudyLibraryScreen({
    super.key,
    required this.db,
    this.initiallyBookmarks = false,
    this.embedded = false,
  });
  @override
  State<StudyLibraryScreen> createState() => _StudyLibraryScreenState();
}

class _StudyLibraryScreenState extends State<StudyLibraryScreen>
    with WidgetsBindingObserver {
  List<StudyLibraryItem> items = [];
  final selected = <String>{};
  final search = TextEditingController();
  late bool bookmarks = widget.initiallyBookmarks;
  String? subject, error;
  String owner = '';
  bool loading = true, busy = false;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) reload();
  }

  @override
  void dispose() {
    generation++;
    search.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> reload() async {
    if (!mounted) return;
    final ticket = ++generation;
    final user = currentLearnerId();
    setState(() {
      // A spinner-only refresh shrinks the list and clamps its scroll offset.
      loading = items.isEmpty || owner != user;
      error = null;
      selected.clear();
      if (owner != user) items = [];
      owner = user;
    });
    try {
      final result = await StudyLibraryRepository(widget.db).load(user);
      if (!mounted || ticket != generation || user != currentLearnerId()) {
        return;
      }
      setState(() {
        items = result;
        loading = false;
        if (!items.any((i) => i.subject == subject)) subject = null;
      });
    } catch (_) {
      if (mounted && ticket == generation) {
        setState(() {
          loading = false;
          error = 'Çalışma listen yüklenemedi.';
        });
      }
    }
  }

  Future<void> toggleBookmark(StudyLibraryItem item) async {
    if (busy || owner != currentLearnerId()) return;
    setState(() => busy = true);
    try {
      await StudySessionStore(
        widget.db,
        owner,
      ).setBookmark(item.task.id, !item.bookmarked);
      await reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('İşaret değiştirilemedi. Yeniden dene.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> start() async {
    if (busy || selected.isEmpty || owner != currentLearnerId()) return;
    setState(() => busy = true);
    try {
      await chooseStudy(
        context,
        widget.db,
        'Seçtiğim sorular',
        SessionType.mockQuiz,
        selectedIds: Set.of(selected),
      );
      if (mounted) await reload();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visible = filterStudyLibrary(
      items,
      bookmarks: bookmarks,
      subject: subject,
      query: search.text,
    );
    final subjects =
        items
            .where((i) => bookmarks ? i.bookmarked : i.mistaken)
            .map((i) => i.subject)
            .toSet()
            .toList()
          ..sort();
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text('Çalışma merkezim'),
              actions: [
                IconButton(
                  tooltip: 'Listeyi yenile',
                  onPressed: busy || loading ? null : reload,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    children: [
                      Text(
                        'Çalışma merkezim',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sakladıkların ve yeniden bakmak istediklerin.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: _LibraryTab(
                              label: 'Tekrar',
                              count: items.where((i) => i.mistaken).length,
                              icon: Icons.replay_rounded,
                              selected: !bookmarks,
                              onTap: busy
                                  ? null
                                  : () => setState(() {
                                      bookmarks = false;
                                      subject = null;
                                      selected.clear();
                                    }),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _LibraryTab(
                              label: 'Kaydedilenler',
                              count: items.where((i) => i.bookmarked).length,
                              icon: Icons.bookmark_border_rounded,
                              selected: bookmarks,
                              onTap: busy
                                  ? null
                                  : () => setState(() {
                                      bookmarks = true;
                                      subject = null;
                                      selected.clear();
                                    }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: search,
                        enabled: !busy,
                        onChanged: (_) => setState(selected.clear),
                        decoration: const InputDecoration(
                          hintText: 'Soru veya konu ara',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey(subject),
                        initialValue: subject ?? '',
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Konu',
                          prefixIcon: Icon(Icons.filter_list_rounded),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Tüm konular'),
                          ),
                          for (final name in subjects)
                            DropdownMenuItem(
                              value: name,
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: busy
                            ? null
                            : (value) => setState(() {
                                subject = value == '' ? null : value;
                                selected.clear();
                              }),
                      ),
                      const SizedBox(height: 16),
                      if (!bookmarks)
                        Text(
                          'Yanlış yanıtlar ve öz değerlendirmede tekrar seçtiklerin.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      if (loading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (error != null)
                        TextButton(
                          onPressed: reload,
                          child: Text('$error Yeniden dene'),
                        )
                      else if (visible.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 20),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.outlineVariant),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                bookmarks
                                    ? Icons.bookmark_border_rounded
                                    : Icons.done_all_rounded,
                                color: colors.primary,
                                size: 28,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                search.text.isNotEmpty || subject != null
                                    ? 'Bu filtrelerle eşleşen soru yok.'
                                    : bookmarks
                                    ? 'Henüz işaretli sorun yok. Çalışma sırasında yer imi simgesine dokunabilirsin.'
                                    : 'Tekrar bekleyen yanlışın yok. Yeni bir çalışma tamamladığında listen güncellenir.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        )
                      else ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                                    final ids = visible
                                        .map((i) => i.task.id)
                                        .toSet();
                                    if (selected.containsAll(ids)) {
                                      selected.clear();
                                    } else {
                                      selected.addAll(ids);
                                    }
                                  }),
                            child: Text(
                              selected.length == visible.length
                                  ? 'Seçimi temizle'
                                  : 'Görünen ${visible.length} soruyu seç',
                            ),
                          ),
                        ),
                        for (final item in visible)
                          Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            color: selected.contains(item.task.id)
                                ? colors.primaryContainer
                                : colors.surfaceContainerLow,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: selected.contains(item.task.id),
                                    onChanged: busy
                                        ? null
                                        : (value) => setState(() {
                                            if (value == true) {
                                              selected.add(item.task.id);
                                            } else {
                                              selected.remove(item.task.id);
                                            }
                                          }),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${item.subject} · ${item.kind}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            item.prompt,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(height: 1.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: item.bookmarked
                                        ? 'İşareti kaldır'
                                        : 'Soruyu işaretle',
                                    onPressed: busy
                                        ? null
                                        : () => toggleBookmark(item),
                                    icon: Icon(
                                      item.bookmarked
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: busy || loading || selected.isEmpty
                          ? null
                          : start,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          selected.isEmpty
                              ? 'Çalışmak için soru seç'
                              : '${selected.length} soruyla çalış',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LibraryTab extends StatelessWidget {
  const _LibraryTab({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    this.onTap,
  });
  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), c = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.primaryContainer : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: selected ? c.primary : c.onSurfaceVariant,
                      size: 20,
                    ),
                    const Spacer(),
                    Text(
                      '$count',
                      style: t.textTheme.titleLarge?.copyWith(
                        color: selected ? c.primary : c.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(label, style: t.textTheme.labelLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
