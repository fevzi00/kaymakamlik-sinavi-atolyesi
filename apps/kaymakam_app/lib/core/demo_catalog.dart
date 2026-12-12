/// Stable selection from existing approved IDs, never a question generator.
const demoSubjects = {'Anayasa Hukuku', 'Atatürk İlkeleri ve İnkılap Tarihi'};
const demoDescription =
    'Anayasa Hukuku ve Atatürk İlkeleri ve İnkılap Tarihi: her modda %5’lik seçki, en az 10 soru ücretsiz. Diğer konular Premium ile açılır.';
const freeWorkshopSubjects = {
  'Anayasa Hukuku',
  'Atatürk İlkeleri ve İnkılap Tarihi',
};
const freeWorkshopDescription =
    'Günlük Mozaik herkese ücretsiz. Anayasa Hukuku ve Atatürk İlkeleri ve İnkılap Tarihi için Mozaik Atölye tüm seviyelerde ücretsiz. Deneme 1 ve Deneme 2 de ücretsizdir.';

bool isFreeWorkshop(String subject, {bool daily = false}) =>
    daily || freeWorkshopSubjects.contains(subject);

/// Five percent rounded down, with a minimum of ten existing questions.
/// A smaller future pool exposes only what exists; it never generates fillers.
int demoQuestionLimit(int total) =>
    total < 10 ? total : (total ~/ 20).clamp(10, total);
const demoModeNames = {
  'quiz',
  'trueFalse',
  'fillBlank',
  'flashcard',
  'recall',
  'compass',
};

class DemoEntry {
  const DemoEntry(
    this.id,
    this.subject,
    this.mode, {
    this.topic = '',
    this.quality = 0,
  });
  final String id, subject, mode;
  final String topic;
  final int quality;

  factory DemoEntry.fromPayload(String id, Map<String, dynamic> payload) {
    final source = payload['source'];
    bool text(dynamic value) => value is String && value.trim().isNotEmpty;
    final explanation = payload['explanation'];
    // Transparency: completeness proxies, not an expert/legal correctness score.
    final quality =
        (explanation is String && explanation.trim().length >= 40 ? 4 : 0) +
        (source is Map && text(source['title']) ? 3 : 0) +
        (source is Map && text(source['location']) ? 3 : 0) +
        (text(payload['source_reference']) ? 3 : 0) +
        (text(payload['learning_objective']) ? 1 : 0);
    return DemoEntry(
      id,
      (payload['subject_id'] ?? payload['subject'] ?? '').toString(),
      (payload['production_mode'] ?? '').toString(),
      topic:
          (payload['subtopic_id'] ??
                  payload['subtopic'] ??
                  payload['topic_id'] ??
                  payload['topic'] ??
                  'Genel')
              .toString(),
      quality: quality,
    );
  }
}

Set<String> selectDemoIds(Iterable<DemoEntry> entries) {
  final groups = <String, Map<String, List<DemoEntry>>>{};
  final result = <String>{};
  final seen = <String>{};
  for (final entry in entries) {
    if (!demoSubjects.contains(entry.subject) ||
        !demoModeNames.contains(entry.mode) ||
        !seen.add(entry.id)) {
      continue;
    }
    final key = '${entry.subject}\u0000${entry.mode}';
    groups
        .putIfAbsent(key, () => {})
        .putIfAbsent(entry.topic, () => [])
        .add(entry);
  }
  int compare(DemoEntry a, DemoEntry b) {
    final rank = b.quality.compareTo(a.quality);
    return rank == 0 ? a.id.compareTo(b.id) : rank;
  }

  for (final topics in groups.values) {
    final buckets = topics.values.toList();
    for (final bucket in buckets) {
      bucket.sort(compare);
    }
    buckets.sort((a, b) => compare(a.first, b.first));
    final positions = {for (final bucket in buckets) bucket: 0};
    final quota = demoQuestionLimit(
      buckets.fold<int>(0, (total, bucket) => total + bucket.length),
    );
    var selected = 0;
    while (selected < quota) {
      final available = buckets
          .where((bucket) => positions[bucket]! < bucket.length)
          .toList();
      if (available.isEmpty) break;
      available.sort((a, b) {
        final ai = positions[a]!, bi = positions[b]!;
        final quality = b[bi].quality.compareTo(a[ai].quality);
        if (quality != 0) return quality;
        final diversity = ai.compareTo(bi);
        return diversity == 0 ? a[ai].id.compareTo(b[bi].id) : diversity;
      });
      final bucket = available.first;
      final index = positions[bucket]!;
      result.add(bucket[index].id);
      positions[bucket] = index + 1;
      selected++;
    }
  }
  return result;
}
