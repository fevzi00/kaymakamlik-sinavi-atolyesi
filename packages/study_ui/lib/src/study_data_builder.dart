import 'dart:async';

import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:learning_progress/learning_progress.dart';

/// Recomputes on database changes, midnight and foregrounding.
class StudyDataBuilder extends StatefulWidget {
  final ExamDatabase db;
  final String Function() learnerId;
  final Widget Function(BuildContext, StudySummary) builder;
  const StudyDataBuilder({
    super.key,
    required this.db,
    required this.learnerId,
    required this.builder,
  });
  @override
  State<StudyDataBuilder> createState() => _StudyDataBuilderState();
}

class _StudyDataBuilderState extends State<StudyDataBuilder>
    with WidgetsBindingObserver {
  late Stream<StudySummary> _stream;
  late String _user;
  Timer? _midnight;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  void _refresh() {
    _user = widget.learnerId();
    _stream = StudySummaryRepository(widget.db).watch(_user);
    _midnight?.cancel();
    final now = DateTime.now();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        if (mounted) setState(_refresh);
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(_refresh);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<StudySummary>(
    key: ValueKey(_user),
    stream: _stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: TextButton(
            onPressed: () => setState(_refresh),
            child: const Text('Çalışma verileri yüklenemedi. Yeniden dene'),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return widget.builder(context, snapshot.data!);
    },
  );
}
