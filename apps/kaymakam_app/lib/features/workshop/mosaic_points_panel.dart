import 'package:flutter/material.dart';
import 'package:study_ui/study_ui.dart' as shared;
import 'package:data_layer/data_layer.dart';

import 'workshop_screen.dart';

class MosaicPointsPanel extends StatelessWidget {
  const MosaicPointsPanel({super.key, required this.db, required this.user});
  final ExamDatabase db;
  final String user;
  @override
  Widget build(BuildContext context) => shared.MosaicPointsPanel(
    db: db,
    user: user,
    onHistory: (context, daily) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkshopHistoryScreen(db: db, daily: daily),
      ),
    ),
  );
}
