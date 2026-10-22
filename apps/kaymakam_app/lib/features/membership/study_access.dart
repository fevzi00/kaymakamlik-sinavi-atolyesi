import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;

import '../../core/demo_catalog.dart';
import 'membership_runtime.dart';
import 'membership_screen.dart';

bool hasFullStudyAccess(BuildContext context, {bool listen = false}) {
  final scope = listen
      ? context.dependOnInheritedWidgetOfExactType<MembershipScope>()
      : context.getInheritedWidgetOfExactType<MembershipScope>();
  return scope?.notifier?.hasFullStudyAccess ??
      !const bool.fromEnvironment(
        'DEMO_ACCESS_ENABLED',
        defaultValue: kReleaseMode,
      );
}

Future<Set<String>?> allowedStudyIds(
  BuildContext context,
  ExamDatabase db,
) async {
  if (hasFullStudyAccess(context)) return null;
  // Parse through the actual engine first: malformed content must not take a slot.
  final parsed = await SessionBuilder(db)
      .buildSession(type: SessionType.mockQuiz, limit: 2147483647);
  final valid = parsed.map((task) => task.id).toSet();
  final entries = <DemoEntry>[];
  for (final object in await db.select(db.contentObjects).get()) {
    if (!valid.contains(object.id)) continue;
    final payload = jsonDecode(object.payload) as Map<String, dynamic>;
    final subject = payload['subject_id'] ?? payload['subject'];
    final mode = payload['production_mode'];
    if (subject is String && mode is String) {
      entries.add(DemoEntry.fromPayload(object.id, payload));
    }
  }
  return selectDemoIds(entries);
}

bool hasWorkshopAccess(
  BuildContext context,
  String subject, {
  bool daily = false,
  bool listen = false,
}) {
  final full = hasFullStudyAccess(context, listen: listen);
  return isFreeWorkshop(subject, daily: daily) || full;
}

Future<bool> requireFullStudyAccess(
  BuildContext context,
  String feature,
) async {
  if (hasFullStudyAccess(context)) return true;
  final open = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (dialog) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(alignment: Alignment.centerLeft, child: PremiumBadge()),
            const SizedBox(height: 16),
            Text(
              '$feature kilidini aç',
              style: Theme.of(dialog).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            const Text(
              'Tam Erişim ile tüm konular, altı öğrenme modu, Mozaik Atölye ve denemeler senin. Tek seferlik satın alma; abonelik ve uygulama hesabı gerekmez.',
            ),
            const SizedBox(height: 16),
            const Text(
              'Reklamsız çalışma',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Bu test sürümünde reklam gösterilmiyor.',
              style: Theme.of(dialog).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Premium’u incele'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Ücretsiz devam et'),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || open != true) return false;
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MembershipScreen()),
  );
  return context.mounted && hasFullStudyAccess(context);
}

class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 13,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 5),
          Text(
            'Premium',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class LockedStudyScreen extends StatelessWidget {
  const LockedStudyScreen({super.key, required this.feature, this.onRetry});
  final String feature;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tam Erişim')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 16),
            Text(
              '$feature için Tam Erişim gerekir.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Satın aldıysan internete bağlanıp satın alımlarını geri yükle. Çalışma kayıtların korunur.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                if (await requireFullStudyAccess(context, feature)) {
                  onRetry?.call();
                }
              },
              child: const Text('Tam Erişim / geri yükle'),
            ),
          ],
        ),
      ),
    ),
  );
}
