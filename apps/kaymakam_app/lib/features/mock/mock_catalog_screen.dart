import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';

import 'mock_exam_screen.dart';
import '../membership/study_access.dart';

class MockCatalogScreen extends StatelessWidget {
  final ExamDatabase db;
  const MockCatalogScreen({super.key, required this.db});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Deneme atölyesi'),
      actions: [
        IconButton(
          tooltip: 'Deneme geçmişi',
          icon: const Icon(Icons.history),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MockHistoryScreen(db: db)),
          ),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Bölüm bölüm,\nsınava doğru.',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            const Text(
              'Mevcut soru bankasından hazırlanan dört bölüm denemesi. '
              'Derslerin soru sayısı sabittir; alt konular dengeli ve dönüşümlü seçilir. '
              'Cevaplar ve açıklamalar deneme sonunda açılır.',
            ),
            const SizedBox(height: 12),
            const Text(
              '2025-Kaymakamlık/2 ders dağılımı referans alınmıştır. '
              'Türkçe dahil değildir. Bunlar uygulamaya özel bölüm çalışmalarıdır; '
              'resmî sınav, resmî alt konu dağılımı veya ÖSYM puanı değildir. '
              'Süre sınırı yoktur; çalışma süren ölçülür.',
            ),
            const SizedBox(height: 20),
            for (final blueprint in kaymakamMockBlueprints)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        blueprint.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (!hasFullStudyAccess(context, listen: true)) ...[
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: PremiumBadge(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      for (final subject in blueprint.subjects)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '${subject.title} · ${subject.questions} soru',
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () async {
                          if (!await requireFullStudyAccess(
                                context,
                                'Bölüm denemeleri',
                              ) ||
                              !context.mounted) {
                            return;
                          }
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MockExamScreen(db: db, blueprint: blueprint),
                            ),
                          );
                        },
                        child: Text(
                          hasFullStudyAccess(context, listen: true)
                              ? '${blueprint.total} soruluk denemeyi başlat'
                              : 'Premium ile aç · ${blueprint.total} soru',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
