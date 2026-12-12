import 'package:flutter/material.dart';
import 'package:study_ui/study_ui.dart' as shared;
import 'package:data_layer/data_layer.dart';

import '../../core/study_data_builder.dart';
import '../workshop/mosaic_points_panel.dart';

export 'package:study_ui/src/progress_screen.dart' show WeekActivity;

class ProgressScreen extends StatelessWidget {
  final ExamDatabase db;
  final bool embedded;
  const ProgressScreen({super.key, required this.db, this.embedded = false});
  @override
  Widget build(BuildContext context) => shared.ProgressScreen(
    db: db,
    embedded: embedded,
    learnerId: currentLearnerId,
    pointsPanel: (_) => MosaicPointsPanel(db: db, user: currentLearnerId()),
  );
}

class GoalEditor extends shared.GoalEditor {
  const GoalEditor({
    super.key,
    required super.db,
    required super.user,
    required super.goal,
  }) : super(learnerId: currentLearnerId);
}
