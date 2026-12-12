import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/study_storage.dart';

class WorkshopHistoryScreen extends StatefulWidget {
  final ExamDatabase db;
  final bool daily;
  final String Function() learnerId;
  const WorkshopHistoryScreen({
    super.key,
    required this.db,
    required this.learnerId,
    this.daily = false,
  });
  @override
  State<WorkshopHistoryScreen> createState() => _WorkshopHistoryScreenState();
}

class _WorkshopHistoryScreenState extends State<WorkshopHistoryScreen> {
  late final String user = widget.learnerId();
  late Future<List<WorkshopRecord>> records = WorkshopStore(
    widget.db,
    user,
  ).history(daily: widget.daily);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.daily ? 'Günlük Mozaik puanları' : 'Mozaik Atölye puanları',
      ),
    ),
    body: FutureBuilder<List<WorkshopRecord>>(
      future: records,
      builder: (context, snapshot) {
        if (user != widget.learnerId()) {
          return const Center(
            child: Text('Hesap değişti. Bu ekranı yeniden aç.'),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() {
                records = WorkshopStore(
                  widget.db,
                  user,
                ).history(daily: widget.daily);
              }),
              child: const Text('Yüklenemedi · yeniden dene'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final rows = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Kendi gelişim günlüğün.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            const Text(
              'En yeni çalışma üstte. Bu puanlar bir sıralama ya da sınav başarı ölçümü değildir. Bu cihazdaki kişisel çalışma geçmişinde saklanır.',
            ),
            const SizedBox(height: 24),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Wrap(
                  spacing: 28,
                  runSpacing: 16,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rows.fold<int>(0, (sum, r) => sum + r.points)}',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const Text('Toplam puan'),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rows.length}',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const Text('Tamamlanan çalışma'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (rows.isEmpty)
              const Text(
                'İlk Mozaik Atölye tamamlandığında puanın burada görünecek.',
              )
            else
              for (final record in rows)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          widget.daily
                              ? Icons.wb_sunny_outlined
                              : Icons.auto_awesome_mosaic_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.subject,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${record.date.day.toString().padLeft(2, '0')}.${record.date.month.toString().padLeft(2, '0')}.${record.date.year} · ${widget.daily ? "Günlük görev" : record.level.title}',
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '+${record.points} puan',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    ),
  );
}
