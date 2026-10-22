import 'dart:io';

import 'package:yaml/yaml.dart';

/// İzin verilen paket bağımlılık kenarları (yalnızca alttan üste).
///
/// Anahtar paket, değerdeki paketlere bağımlı olabilir. Yeni bir kenar
/// eklemek bilinçli bir mimari karardır ve ADR gerektirir.
const Map<String, Set<String>> allowedEdges = {
  'core': {},
  'content_model': {'core'},
  'question_engine': {'core', 'content_model'},
  'learning_engine': {'core', 'content_model', 'question_engine'},
  'learning_progress': {'core', 'learning_engine'},
  'exam_engine': {'core', 'learning_engine'},
  'data_layer': {
    'core',
    'content_model',
    'question_engine',
    'learning_engine',
    'learning_progress',
    'exam_engine',
  },
};

/// `packages/` içinde geçmesi yasak sınav adları (büyük/küçük harf duyarsız).
const List<String> forbiddenExamNames = [
  'kaymakam',
  'yokdil',
  'yökdil',
  'kpss',
  'osym',
  'ösym',
];

/// Depoyu denetler ve ihlal açıklamalarını döndürür.
List<String> checkRepository(Directory root) {
  final violations = <String>[];
  final packagesDir = Directory('${root.path}/packages');
  if (!packagesDir.existsSync()) {
    return ['packages/ dizini bulunamadı: ${packagesDir.path}'];
  }

  for (final entity in packagesDir.listSync().whereType<Directory>()) {
    final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
    violations
      ..addAll(_checkDependencies(name, entity))
      ..addAll(_checkExamNames(name, entity));
  }
  return violations;
}

List<String> _checkDependencies(String name, Directory dir) {
  final pubspec = File('${dir.path}/pubspec.yaml');
  if (!pubspec.existsSync()) return ['$name: pubspec.yaml yok'];

  final allowed = allowedEdges[name];
  if (allowed == null) {
    return ['$name: allowedEdges içinde tanımlı değil (ADR ile ekleyin)'];
  }

  final yaml = loadYaml(pubspec.readAsStringSync()) as YamlMap;
  final deps = yaml['dependencies'] as YamlMap? ?? YamlMap();
  final violations = <String>[];
  for (final dep in deps.keys.cast<String>()) {
    if (allowedEdges.containsKey(dep) && !allowed.contains(dep)) {
      violations.add('$name → $dep bağımlılığı izinli değil');
    }
  }
  return violations;
}

List<String> _checkExamNames(String name, Directory dir) {
  final violations = <String>[];
  for (final file in dir.listSync(recursive: true).whereType<File>()) {
    final path = file.path.replaceAll('\\', '/');
    if (path.contains('/.dart_tool/') || path.contains('/build/')) continue;
    if (!(path.endsWith('.dart') ||
        path.endsWith('.yaml') ||
        path.endsWith('.md'))) {
      continue;
    }
    final lowerPath = path.toLowerCase();
    final content = file.readAsStringSync().toLowerCase();
    for (final term in forbiddenExamNames) {
      if (lowerPath.contains(term) || content.contains(term)) {
        violations.add('$name: yasak sınav adı "$term" → $path');
        break;
      }
    }
  }
  return violations;
}
