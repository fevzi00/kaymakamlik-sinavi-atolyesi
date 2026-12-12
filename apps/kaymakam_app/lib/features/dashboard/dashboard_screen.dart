import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:study_ui/study_ui.dart' show NotebookHome;

export 'package:study_ui/study_ui.dart' show NotebookHome, modeLabels;

import '../../core/study_data_builder.dart';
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
        preview: !hasFullStudyAccess(context, listen: true),
        mockPreview: false,
        mockSubtitle: '20 hazır deneme · İlk 2 deneme ücretsiz',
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
        onMock: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MockCatalogScreen(db: db)),
          );
        },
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
