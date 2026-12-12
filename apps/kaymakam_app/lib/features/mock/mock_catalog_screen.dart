import 'package:data_layer/data_layer.dart';
import 'package:flutter/material.dart';

import 'mock_exam_screen.dart';
import 'prepared_mocks.dart';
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
              'Hazırsan,\nDeneme 1 ile başla.',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '20 hazır deneme',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Her denemede 100 soru ve 8 ders.\nDeneme 1 ve Deneme 2 ücretsiz.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sorular ve sıraları önceden belirlenmiştir. Cevaplar ve açıklamalar deneme sonunda açılır.',
            ),
            const SizedBox(height: 8),
            const Text(
              'Türkçe dahil değildir. Resmî sınav veya ÖSYM puanı değildir. Denemeler arasında ortak sorular bulunabilir. Süre sınırı yoktur; çalışma süren ölçülür.',
            ),
            const SizedBox(height: 20),
            for (var number = 1; number <= preparedMockCount; number++)
              _PreparedMockCard(db: db, number: number),
          ],
        ),
      ),
    ),
  );
}

class _PreparedMockCard extends StatelessWidget {
  const _PreparedMockCard({required this.db, required this.number});
  final ExamDatabase db;
  final int number;
  @override
  Widget build(BuildContext context) {
    final free = isFreePreparedMock(number);
    final accessible = free || hasFullStudyAccess(context, listen: true);
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deneme $number',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Text('100 soru · 8 ders'),
                    ],
                  ),
                ),
                if (free)
                  const Chip(label: Text('Ücretsiz'))
                else if (!accessible)
                  const Icon(Icons.lock_outline_rounded),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: ValueKey('start-mock-$number'),
              onPressed: () async {
                if (!free &&
                    !await requireFullStudyAccess(context, 'Deneme $number')) {
                  return;
                }
                if (!context.mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MockExamScreen(
                      db: db,
                      blueprint: preparedMockBlueprint(number),
                      preparedExamNumber: number,
                    ),
                  ),
                );
              },
              child: Text(accessible ? 'Denemeyi başlat' : 'Tam Erişim ile aç'),
            ),
          ],
        ),
      ),
    );
  }
}
