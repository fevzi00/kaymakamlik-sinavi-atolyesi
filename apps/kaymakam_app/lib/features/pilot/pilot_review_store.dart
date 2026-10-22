import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'pilot_content.dart';

class PilotReviewSnapshot {
  final int index;
  final Map<String, PilotReview> reviews;
  const PilotReviewSnapshot(this.index, this.reviews);
}

/// Isolated device-local editorial notes, never learning events or cloud data.
class PilotReviewStore {
  static const storageKey = 'editorial.pilot.constitution-v1.reviews';
  Future<void> _writes = Future.value();

  Future<String?> recoveryData() async =>
      (await SharedPreferences.getInstance()).getString(storageKey);

  Future<void> clear() async {
    await _writes;
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.remove(storageKey)) {
      throw StateError('Pilot inceleme kaydı silinemedi.');
    }
  }

  String _signature(List<PilotQuestion> questions) => jsonEncode([
    for (final q in questions)
      [q.id, q.kind, q.prompt, q.answer, q.options, q.article, q.explanation],
  ]);

  Future<PilotReviewSnapshot> load(List<PilotQuestion> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return PilotReviewSnapshot(0, {});
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> ||
        data['schema'] != 1 ||
        data['signature'] != _signature(questions)) {
      throw const FormatException(
        'Kayıtlı inceleme farklı bir pilot içeriğe ait veya bozuk. Kayıt korunuyor.',
      );
    }
    final index = data['index'];
    final rows = data['reviews'];
    if (index is! int ||
        index < 0 ||
        index >= questions.length ||
        rows is! Map<String, dynamic>) {
      throw const FormatException('Geçersiz pilot inceleme kaydı.');
    }
    final ids = questions.map((q) => q.id).toSet();
    final reviews = <String, PilotReview>{};
    for (final entry in rows.entries) {
      final row = entry.value;
      if (!ids.contains(entry.key) ||
          row is! Map<String, dynamic> ||
          row['note'] is! String ||
          (row['note'] as String).length > 2000 ||
          row['issues'] is! List ||
          !(row['issues'] as List).every(
            (issue) =>
                ['Hatalı', 'Belirsiz', 'Açıklama yetersiz'].contains(issue),
          )) {
        throw const FormatException(
          'Geçersiz inceleme notu. Kayıt değiştirilmedi.',
        );
      }
      reviews[entry.key] = PilotReview()
        ..note = row['note'] as String
        ..issues.addAll(List<String>.from(row['issues'] as List));
    }
    return PilotReviewSnapshot(index, reviews);
  }

  Future<void> save(
    List<PilotQuestion> questions,
    int index,
    Map<String, PilotReview> reviews,
  ) {
    // Capture mutable notes now, and serialize writes so older saves cannot win.
    final raw = jsonEncode({
      'schema': 1,
      'signature': _signature(questions),
      'index': index,
      'reviews': {
        for (final e in reviews.entries)
          e.key: {'note': e.value.note, 'issues': e.value.issues.toList()},
      },
    });
    final write = _writes.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(storageKey, raw)) {
        throw StateError('İnceleme kaydedilemedi.');
      }
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
