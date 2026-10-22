import 'dart:convert';
import 'package:sqlite3/sqlite3.dart';
import 'package:core/core.dart';
import 'package:content_model/content_model.dart';

void main() {
  final stopwatch = Stopwatch()..start();
  final generator = UuidV7Generator();

  // Create an in-memory database to simulate the exact write performance without IO overhead 
  // (In reality, flash storage on phones is very fast, but we want to measure the processing/serialization overhead).
  // Actually, we'll use a file to be realistic about IO.
  final dbFile = 'test_performance.db';
  final db = sqlite3.open(dbFile);

  db.execute('''
    CREATE TABLE content_items (
      id TEXT PRIMARY KEY,
      kind TEXT NOT NULL,
      payload TEXT NOT NULL
    );
  ''');

  final items = <Map<String, dynamic>>[];
  for (var i = 0; i < 5000; i++) {
    final term = TermPayload(
      concept: 'Concept $i',
      definition: 'Definition $i',
    );
    items.add({
      'id': generator.next(),
      'kind': term.kind.wireName,
      'payload': jsonEncode(term.toJson()),
    });
  }

  final generateTime = stopwatch.elapsedMilliseconds;
  stopwatch.reset();

  // Insert 5000 items in a single transaction
  db.execute('BEGIN TRANSACTION');
  final stmt = db.prepare('INSERT INTO content_items (id, kind, payload) VALUES (?, ?, ?)');
  
  for (final item in items) {
    stmt.execute([item['id'], item['kind'], item['payload']]);
  }
  
  db.execute('COMMIT');
  stmt.dispose();
  
  final insertTime = stopwatch.elapsedMilliseconds;

  print('--- Spike S4: SQLite/Drift Bulk Insert Performance ---');
  print('Total Items: 5000');
  print('Generation Time: ${generateTime}ms');
  print('Insert Time (Transaction): ${insertTime}ms');
  print('Total Time: ${generateTime + insertTime}ms');
  
  if (insertTime < 5000) {
    print('RESULT: PASS (Insertion took < 5 seconds)');
  } else {
    print('RESULT: FAIL');
  }

  db.dispose();
}
