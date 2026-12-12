import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;

import '../../core/demo_catalog.dart';
import 'membership_runtime.dart';
import 'premium_welcome.dart';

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
  await showPremiumOffer(context);
  return context.mounted && hasFullStudyAccess(context);
}

class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'Premium erişimini incele',
      child: InkWell(
        onTap: () => requireFullStudyAccess(context, 'Bu içerik'),
        borderRadius: BorderRadius.circular(7),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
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
            ),
          ),
        ),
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
