import 'dart:convert';
import 'dart:io';

import 'package:content_model/content_model.dart';
import 'package:core/core.dart';

void main() {
  final stopwatch = Stopwatch()..start();
  final generator = UuidV7Generator();

  final items = <Map<String, dynamic>>[];

  // Generate 5000 items (2500 terms, 2500 facts)
  for (var i = 0; i < 2500; i++) {
    final term = TermPayload(
      concept: 'Concept $i',
      definition: 'This is a somewhat long definition for concept $i to simulate real content length. It might span a few sentences.',
      aliases: ['Alias 1 for $i', 'Alias 2 for $i'],
    );
    
    items.add({
      'id': generator.next(),
      'kind': term.kind.wireName,
      'payload': term.toJson(),
      'node_id': generator.next(),
    });

    final fact = FactPayload(
      statement: 'Fact $i: This is a verified statement that might be used in true/false or fill in the blanks.',
      prompt: 'What is the fact $i?',
      aliases: ['Alternate statement for fact $i'],
    );

    items.add({
      'id': generator.next(),
      'kind': fact.kind.wireName,
      'payload': fact.toJson(),
      'node_id': generator.next(),
    });
  }

  final generationTime = stopwatch.elapsedMilliseconds;
  stopwatch.reset();

  final manifest = {
    'exam_code': 'kaymakam_2025',
    'version_tag': 'v1.0.0',
    'items': items,
  };

  final jsonString = jsonEncode(manifest);
  final serializationTime = stopwatch.elapsedMilliseconds;
  
  stopwatch.reset();
  final utf8Bytes = utf8.encode(jsonString);
  final encodingTime = stopwatch.elapsedMilliseconds;
  
  stopwatch.reset();
  final gzippedBytes = gzip.encode(utf8Bytes);
  final gzipTime = stopwatch.elapsedMilliseconds;

  print('--- Spike S1: Release Package Generation ---');
  print('Total Items: 5000');
  print('Generation Time: ${generationTime}ms');
  print('Serialization Time (JSON): ${serializationTime}ms');
  print('Encoding Time (UTF-8): ${encodingTime}ms');
  print('Gzip Compression Time: ${gzipTime}ms');
  print('Total Time: ${generationTime + serializationTime + encodingTime + gzipTime}ms');
  print('---');
  print('Raw JSON Size: ${(utf8Bytes.length / 1024 / 1024).toStringAsFixed(2)} MB');
  print('Gzipped Size: ${(gzippedBytes.length / 1024 / 1024).toStringAsFixed(2)} MB');
  
  if (gzippedBytes.length < 8 * 1024 * 1024) {
    print('RESULT: PASS (Size is under 8MB target)');
  } else {
    print('RESULT: FAIL (Size exceeds 8MB target)');
  }
}
