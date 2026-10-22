import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

import 'study_library.dart';

/// A reading view of an authored information card, independent from scored tasks.
class KnowledgeCard {
  final String id, subject, topic, subtopic, topicKey, information;
  final String? label, detail, sourceTitle, sourceReference;
  const KnowledgeCard({
    required this.id,
    required this.subject,
    required this.topic,
    required this.subtopic,
    required this.topicKey,
    required this.information,
    this.label,
    this.detail,
    this.sourceTitle,
    this.sourceReference,
  });
}

class KnowledgeTopic {
  final String key, subject, title;
  final List<KnowledgeCard> cards;
  const KnowledgeTopic(this.key, this.subject, this.title, this.cards);
}

class KnowledgeLibrary {
  final List<KnowledgeCard> cards;
  final Map<String, DateTime> saved;
  const KnowledgeLibrary(this.cards, this.saved);
  List<KnowledgeCard> get savedCards {
    final result = cards.where((c) => saved.containsKey(c.id)).toList();
    result.sort((a, b) => saved[b.id]!.compareTo(saved[a.id]!));
    return result;
  }

  int get unavailableSaved =>
      saved.keys.where((id) => !cards.any((c) => c.id == id)).length;
  List<KnowledgeTopic> topics({String query = ''}) {
    final groups = <String, List<KnowledgeCard>>{};
    for (final card in cards) {
      if (!studySearchKey(
        '${card.subject} ${card.topic} ${card.subtopic} ${card.information}',
      ).contains(studySearchKey(query))) {
        continue;
      }
      groups.putIfAbsent(card.topicKey, () => []).add(card);
    }
    return [
      for (final entry in groups.entries)
        KnowledgeTopic(
          entry.key,
          entry.value.first.subject,
          entry.value.first.topic,
          entry.value,
        ),
    ];
  }
}

class KnowledgeFlowRepository {
  final ExamDatabase db;
  KnowledgeFlowRepository(this.db);
  static const savedKey = 'knowledge-flow-saved-v1';

  Future<List<KnowledgeCard>> cards() async {
    final result = <KnowledgeCard>[];
    for (final object in await db.select(db.contentObjects).get()) {
      if (object.objectType != 'task' || object.kind != 'flashcard') continue;
      try {
        final payload = jsonDecode(object.payload) as Map<String, dynamic>;
        // A recall exercise is not an information card. Premium remains locked.
        if (!isPlayableContentPayload(payload) ||
            (payload['production_mode'] != null &&
                payload['production_mode'] != 'flashcard')) {
          continue;
        }
        final information = _text(payload['back']);
        if (information == null) continue;
        final subject =
            _text(payload['subject']) ??
            _text(payload['subject_id']) ??
            'Genel bilgiler';
        final topic = _text(payload['topic']) ?? 'Temel bilgiler';
        final explanation = _text(payload['explanation']);
        final front = _text(payload['front']);
        final source = payload['source'] is Map
            ? payload['source'] as Map
            : const {};
        result.add(
          KnowledgeCard(
            id: object.id,
            subject: subject,
            topic: topic,
            subtopic: _text(payload['subtopic']) ?? topic,
            topicKey: jsonEncode([
              payload['course_id'] ?? subject,
              payload['topic_id'] ?? topic,
            ]),
            information: information,
            label: front != null && !front.contains('?')
                ? front
                : _text(payload['learning_objective']),
            detail: explanation == information ? null : explanation,
            sourceTitle: _text(source['title']),
            sourceReference: _text(payload['source_reference']),
          ),
        );
      } catch (_) {
        /* One malformed entry must not hide the remaining cards. */
      }
    }
    result.sort((a, b) {
      final course = a.subject.compareTo(b.subject);
      if (course != 0) return course;
      final topic = a.topic.compareTo(b.topic);
      if (topic != 0) return topic;
      final section = a.subtopic.compareTo(b.subtopic);
      return section != 0 ? section : a.id.compareTo(b.id);
    });
    return result;
  }

  Future<Map<String, DateTime>> saved(String user) async {
    final row = await db
        .customSelect(
          'SELECT payload FROM local_study_entries WHERE user_id = ? AND entry_key = ?',
          variables: [Variable(user), const Variable(savedKey)],
        )
        .getSingleOrNull();
    if (row == null) return {};
    final raw = jsonDecode(row.read<String>('payload')) as Map<String, dynamic>;
    return {
      for (final entry in raw.entries)
        if (entry.value is String &&
            DateTime.tryParse(entry.value as String) != null)
          entry.key: DateTime.parse(entry.value as String),
    };
  }

  Future<KnowledgeLibrary> load(String user) => db.transaction(
    () async => KnowledgeLibrary(await cards(), await saved(user)),
  );

  Future<void> setSaved(
    String user,
    String id,
    bool selected,
  ) => db.transaction(() async {
    if (selected && !(await cards()).any((c) => c.id == id)) {
      throw StateError('Bu kart artık erişilebilir değil. İçerikleri yenile.');
    }
    final entries = await saved(user);
    if (selected) {
      entries.putIfAbsent(id, () => DateTime.now().toUtc());
    } else {
      entries.remove(id);
    }
    await db.customStatement(
      'INSERT OR REPLACE INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
      [
        user,
        savedKey,
        jsonEncode(
          entries.map((key, value) => MapEntry(key, value.toIso8601String())),
        ),
      ],
    );
  });
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
