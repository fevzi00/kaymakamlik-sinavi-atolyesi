import 'package:flutter/material.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:study_ui/study_ui.dart';

import '../membership/study_access.dart';
import '../settings/official_sources_screen.dart';

Widget _sourceButton(SessionTask task) => OfficialSourcesButton(task: task);

/// Kaymakamlık keeps its live membership check; SPL never uses this wrapper.
class SessionScreen extends StudySessionScreen {
  final bool demoEligible;
  const SessionScreen({
    super.key,
    required super.tasks,
    required super.userId,
    required super.moduleType,
    required super.onComplete,
    super.learningMode,
    super.subject,
    super.sessionTitle,
    super.initialEvents,
    super.onCheckpoint,
    super.onBookmark,
    super.bookmarkedIds,
    this.demoEligible = false,
  }) : super(sourceButton: _sourceButton);

  @override
  Widget? accessBlock(BuildContext context) =>
      !hasFullStudyAccess(context, listen: true) && !demoEligible
      ? const LockedStudyScreen(feature: 'Bu çalışma')
      : null;
}
