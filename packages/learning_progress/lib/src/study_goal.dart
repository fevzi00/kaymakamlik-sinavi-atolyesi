import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

class StudyGoalRepository {
  final ExamDatabase db;
  static const choices = [5, 10, 20, 30, 50];
  StudyGoalRepository(this.db);
  Future<int> load(String user) async {
    final row = await db
        .customSelect(
          'SELECT payload FROM local_study_entries WHERE user_id = ? AND entry_key = ?',
          variables: [Variable(user), const Variable('daily_goal')],
        )
        .getSingleOrNull();
    if (row == null) return 20;
    final value = jsonDecode(row.read<String>('payload'));
    if (value is! int || !choices.contains(value))
      throw const FormatException('Invalid daily goal');
    return value;
  }

  Future<void> save(String user, int goal) async {
    if (!choices.contains(goal)) throw ArgumentError.value(goal, 'goal');
    await db.customStatement(
      'INSERT OR REPLACE INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
      [user, 'daily_goal', jsonEncode(goal)],
    );
    db.notifyUpdates({
      const TableUpdate('local_study_entries', kind: UpdateKind.update),
    });
  }
}
