import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

bool validMockResult(Map value) {
  final counts = [value['correct'], value['wrong'], value['blank']];
  return value['title'] is String &&
      value['blueprint'] is String &&
      value['date'] is String &&
      DateTime.tryParse(value['date']) != null &&
      value['seconds'] is int &&
      value['seconds'] >= 0 &&
      value['total'] is int &&
      value['total'] > 0 &&
      counts.every((n) => n is int && n >= 0) &&
      counts.fold<int>(0, (a, b) => a + (b as int)) == value['total'];
}

class MockStore {
  final ExamDatabase db;
  final String owner;
  MockStore(this.db, this.owner);

  Future<void> save(String id, Map<String, dynamic> result) async {
    if (!validMockResult(result)) throw ArgumentError('Geçersiz deneme sonucu');
    await db.customStatement(
      'INSERT OR IGNORE INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
      [owner, 'mock:$id', jsonEncode(result)],
    );
  }

  Future<List<Map<String, dynamic>>> history() async {
    final rows = await db
        .customSelect(
          "SELECT payload FROM local_study_entries WHERE user_id = ? AND entry_key LIKE 'mock:%'",
          variables: [Variable.withString(owner)],
        )
        .get();
    final results = <Map<String, dynamic>>[];
    for (final row in rows) {
      try {
        final value =
            jsonDecode(row.read<String>('payload')) as Map<String, dynamic>;
        if (validMockResult(value)) results.add(value);
      } catch (_) {
        /* Ignore invalid legacy entries without modifying them. */
      }
    }
    results.sort(
      (a, b) => (b['date'] as String).compareTo(a['date'] as String),
    );
    return results;
  }
}
