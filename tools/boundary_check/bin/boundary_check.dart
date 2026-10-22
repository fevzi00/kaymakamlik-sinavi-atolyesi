import 'dart:io';

import 'package:boundary_check/boundary_check.dart';

/// Kullanım: `dart run tools/boundary_check/bin/boundary_check.dart [repoKökü]`
void main(List<String> args) {
  final root = args.isEmpty ? Directory.current.path : args.first;
  final violations = checkRepository(Directory(root));
  if (violations.isEmpty) {
    stdout.writeln('boundary_check: ihlal yok.');
    return;
  }
  for (final v in violations) {
    stderr.writeln('İHLAL: $v');
  }
  exit(1);
}
