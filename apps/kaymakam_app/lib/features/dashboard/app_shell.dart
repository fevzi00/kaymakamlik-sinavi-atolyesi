import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:data_layer/data_layer.dart';

import '../../theme/theme_controller.dart';
import '../../core/app_identity.dart';
import '../subject/subject_list_screen.dart';
import '../subject/study_library_screen.dart';
import 'dashboard_screen.dart';
import 'progress_screen.dart';
import '../content/content_packages_screen.dart';
import '../membership/membership_screen.dart';
import '../membership/study_access.dart';
import '../settings/data_screen.dart';
import '../settings/app_info_screen.dart';
import '../settings/official_sources_screen.dart';

class AppShell extends StatefulWidget {
  final ExamDatabase db;
  final SyncService syncService;
  final ThemeController appearance;
  final String? contentNotice;
  const AppShell({
    super.key,
    required this.db,
    required this.syncService,
    required this.appearance,
    this.contentNotice,
  });
  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  int index = 0;
  bool contentNoticeDismissed = false;
  void showToday() => setState(() => index = 0);
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) setState(() => index = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 80 * MediaQuery.textScalerOf(context).scale(18) / 18,
          title: Text(
            appName,
            maxLines: 3,
            softWrap: true,
            overflow: TextOverflow.visible,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontFamily: 'serif', fontSize: 19, height: 1.25),
          ),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Uygulama menüsü',
              onSelected: (value) => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => value == 'premium'
                      ? const MembershipScreen()
                      : value == 'data'
                      ? DataScreen(db: widget.db)
                      : value == 'about'
                      ? const AppInfoScreen()
                      : value == 'sources'
                      ? const OfficialSourcesScreen()
                      : ContentPackagesScreen(db: widget.db),
                ),
              ),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'premium',
                  child: Text('Premium · Tam Erişim'),
                ),
                PopupMenuItem(
                  value: 'content',
                  child: Text('İçerik paketleri'),
                ),
                PopupMenuItem(value: 'about', child: Text('Uygulama hakkında')),
                PopupMenuItem(value: 'sources', child: Text('Resmî kaynaklar')),
                PopupMenuItem(
                  value: 'data',
                  child: Text('Verilerim ve yedekleme'),
                ),
              ],
            ),
            ListenableBuilder(
              listenable: widget.appearance,
              builder: (context, _) => IconButton(
                tooltip: widget.appearance.nextLabel(
                  Theme.of(context).brightness,
                ),
                onPressed: widget.appearance.busy
                    ? null
                    : () async {
                        HapticFeedback.selectionClick();
                        try {
                          await widget.appearance.toggle(
                            Theme.of(context).brightness,
                          );
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Tema tercihi kaydedilemedi. Yeniden dene.',
                                ),
                              ),
                            );
                          }
                        }
                      },
                icon: Icon(
                  widget.appearance.vibrant
                      ? Icons.light_mode_outlined
                      : Theme.of(context).brightness == Brightness.dark
                      ? Icons.palette_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Column(
          children: [
            if (!hasFullStudyAccess(context, listen: true))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ücretsiz önizleme',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MembershipScreen(),
                        ),
                      ),
                      icon: const Icon(
                        Icons.workspace_premium_outlined,
                        size: 16,
                      ),
                      label: const Text('Premium'),
                    ),
                  ],
                ),
              ),
            if (widget.contentNotice != null && !contentNoticeDismissed)
              MaterialBanner(
                content: Text(widget.contentNotice!),
                actions: [
                  TextButton(
                    onPressed: () =>
                        setState(() => contentNoticeDismissed = true),
                    child: const Text('Tamam'),
                  ),
                ],
              ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(index),
                child: switch (index) {
                  0 => DashboardScreen(
                    db: widget.db,
                    syncService: widget.syncService,
                    embedded: true,
                  ),
                  1 => SubjectListScreen(
                    db: widget.db,
                    syncService: widget.syncService,
                    embedded: true,
                  ),
                  2 => StudyLibraryScreen(db: widget.db, embedded: true),
                  _ => ProgressScreen(db: widget.db, embedded: true),
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.outlineVariant)),
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (next) {
              HapticFeedback.selectionClick();
              setState(() => index = next);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.wb_sunny_outlined),
                selectedIcon: Icon(Icons.wb_sunny),
                label: 'Bugün',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Konular',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmarks_outlined),
                selectedIcon: Icon(Icons.bookmarks),
                label: 'Çalışma merkezim',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'İlerlemem',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
