import 'package:data_layer/data_layer.dart';
import 'package:flutter/material.dart';

import 'workshop_screen.dart';
import 'workshop_store.dart';

class MosaicPointsPanel extends StatefulWidget {
  const MosaicPointsPanel({super.key, required this.db, required this.user});
  final ExamDatabase db;
  final String user;

  @override
  State<MosaicPointsPanel> createState() => _MosaicPointsPanelState();
}

class _MosaicPointsPanelState extends State<MosaicPointsPanel> {
  late Stream<List<List<WorkshopRecord>>> records = watch();

  Stream<List<List<WorkshopRecord>>> watch() =>
      Stream<void>.multi((controller) {
        final sub = widget.db.tableUpdates().listen(
          (_) => controller.add(null),
          onError: controller.addError,
        );
        controller.add(null);
        controller.onCancel = sub.cancel;
      }).asyncMap((_) {
        final store = WorkshopStore(widget.db, widget.user);
        return Future.wait([store.history(), store.history(daily: true)]);
      });

  @override
  void didUpdateWidget(covariant MosaicPointsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.db != widget.db || oldWidget.user != widget.user) {
      records = watch();
    }
  }

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<List<List<WorkshopRecord>>>(
        stream: records,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return TextButton.icon(
              onPressed: () => setState(() => records = watch()),
              icon: const Icon(Icons.refresh),
              label: const Text('Mozaik puanlarını yeniden yükle'),
            );
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          return LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                for (var i = 0; i < 2; i++)
                  _ScoreCard(
                    records: snapshot.data![i],
                    daily: i == 1,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            WorkshopHistoryScreen(db: widget.db, daily: i == 1),
                      ),
                    ),
                  ),
              ];
              if (constraints.maxWidth < 340 ||
                  MediaQuery.textScalerOf(context).scale(14) > 20) {
                return Column(
                  children: [
                    cards.first,
                    const SizedBox(height: 10),
                    cards.last,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards.first),
                  const SizedBox(width: 12),
                  Expanded(child: cards.last),
                ],
              );
            },
          );
        },
      );
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.records,
    required this.daily,
    required this.onTap,
  });
  final List<WorkshopRecord> records;
  final bool daily;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), c = Theme.of(context).colorScheme;
    final total = records.fold<int>(0, (sum, record) => sum + record.points);
    final latest = records.firstOrNull;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                daily
                    ? Icons.wb_sunny_outlined
                    : Icons.auto_awesome_mosaic_outlined,
                color: c.primary,
                size: 22,
              ),
              const SizedBox(height: 12),
              Text(
                daily ? 'Günlük Mozaik' : 'Mozaik Atölye',
                style: t.textTheme.labelLarge,
              ),
              const SizedBox(height: 10),
              Text(
                '$total',
                style: t.textTheme.headlineMedium?.copyWith(color: c.primary),
              ),
              Text('toplam puan', style: t.textTheme.bodySmall),
              const SizedBox(height: 16),
              Text(
                latest == null
                    ? 'İlk puanın burada birikecek.'
                    : 'Son çalışma: ${latest.points} puan · ${latest.date.day}.${latest.date.month}.${latest.date.year}',
                style: t.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text('Puan geçmişi', style: t.textTheme.labelMedium),
                  ),
                  const Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
