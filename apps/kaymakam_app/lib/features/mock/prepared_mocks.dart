import 'dart:convert';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/services.dart';
import 'package:learning_engine/learning_engine.dart';

const preparedMockCount = 20;
const freePreparedMockCount = 2;
const preparedMockAsset = 'assets/content/prepared-mocks-v1.json';

bool isFreePreparedMock(int number) =>
    number >= 1 && number <= freePreparedMockCount;

MockBlueprint preparedMockBlueprint(int number) {
  RangeError.checkValueInInterval(number, 1, preparedMockCount, 'number');
  return MockBlueprint(
    'prepared-mock-${number.toString().padLeft(2, '0')}',
    'Deneme $number',
    '100 soru · 8 ders',
    [for (final section in kaymakamMockBlueprints) ...section.subjects],
  );
}

class PreparedMockBank {
  PreparedMockBank._(this.questionIds);
  final List<List<String>> questionIds;

  factory PreparedMockBank.parse(String source) {
    final raw = jsonDecode(source);
    if (raw is! Map ||
        raw['format'] != 'prepared-kaymakam-mocks-v1' ||
        raw['exams'] is! List ||
        (raw['exams'] as List).length != preparedMockCount) {
      throw const FormatException('Hazır deneme paketi geçersiz.');
    }
    final plans = <List<String>>[];
    for (final (index, exam) in (raw['exams'] as List).indexed) {
      if (exam is! Map ||
          exam['number'] != index + 1 ||
          exam['questionIds'] is! List) {
        throw const FormatException('Hazır deneme sırası geçersiz.');
      }
      final ids = (exam['questionIds'] as List).cast<String>();
      if (ids.length != 100 || ids.toSet().length != 100) {
        throw const FormatException('Deneme 100 farklı soru içermeli.');
      }
      plans.add(List.unmodifiable(ids));
    }
    return PreparedMockBank._(List.unmodifiable(plans));
  }
}

Future<List<SessionTask>> buildPreparedMock(ExamDatabase db, int number) async {
  final blueprint = preparedMockBlueprint(number);
  final bank = PreparedMockBank.parse(
    await rootBundle.loadString(preparedMockAsset),
  );
  final ids = bank.questionIds[number - 1];
  final tasks = <SessionTask>[];
  var offset = 0;
  for (final subject in blueprint.subjects) {
    final segment = ids.skip(offset).take(subject.questions).toList();
    final pool = await SessionBuilder(db).buildSession(
      type: SessionType.mockQuiz,
      subjectId: subject.title,
      learningMode: LearningMode.quiz,
      allowedIds: segment.toSet(),
      limit: 100,
    );
    final byId = {
      for (final task in pool)
        if (task.task is TaskSingleChoice && task.authoredMode == 'quiz')
          task.id: task,
    };
    for (final id in segment) {
      final task = byId[id];
      if (task == null) {
        throw StateError('Hazır denemenin bir sorusu kullanılamıyor.');
      }
      tasks.add(task);
    }
    offset += subject.questions;
  }
  return tasks;
}
