import 'dart:convert';

import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:learning_engine/learning_engine.dart';

import 'study_session_store.dart';

class StudyLibraryItem {
  final SessionTask task;
  final String subject;
  final bool mistaken, bookmarked;
  const StudyLibraryItem(
    this.task,
    this.subject,
    this.mistaken,
    this.bookmarked,
  );
  String get prompt => task.task.map(
    singleChoice: (t) => t.prompt,
    trueFalse: (t) => t.statement,
    matching: (t) => t.prompt,
    fillBlank: (t) => t.text,
    flashcard: (t) => t.front,
  );
  String get kind => task.task.map(
    singleChoice: (_) => 'Çoktan seçmeli',
    trueFalse: (_) => 'Doğru / yanlış',
    matching: (_) => 'Eşleştirme',
    fillBlank: (_) => 'Boşluk doldurma',
    flashcard: (_) => 'Bilgi kartı',
  );
}

String studySearchKey(String text) =>
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase().trim();

List<StudyLibraryItem> filterStudyLibrary(
  List<StudyLibraryItem> items, {
  required bool bookmarks,
  String? subject,
  String query = '',
}) => items
    .where(
      (item) =>
          (bookmarks ? item.bookmarked : item.mistaken) &&
          (subject == null || item.subject == subject) &&
          studySearchKey('${item.prompt} ${item.subject}')
              .contains(studySearchKey(query)),
    )
    .toList();

class StudyLibraryRepository {
  final ExamDatabase db;
  StudyLibraryRepository(this.db);
  Future<List<StudyLibraryItem>> load(String user) => db.transaction(() async {
    final bookmarks = await StudySessionStore(db, user).bookmarks();
    final states = await db.select(db.userItemStates).get();
    final mistakes = {
      for (final s in states)
        if (s.userId == user && s.consecutiveCorrects == 0) s.objectId,
    };
    final tasks = await SessionBuilder(db).buildSession(
      type: SessionType.mockQuiz,
      userId: user,
      limit: 2147483647,
      allowedIds: {...bookmarks, ...mistakes},
    );
    final objects = await db.select(db.contentObjects).get();
    final subjects = <String, String>{};
    for (final object in objects) {
      try {
        final payload = jsonDecode(object.payload) as Map<String, dynamic>;
        subjects[object.id] =
            (payload['subject'] ?? payload['subject_id'] ?? 'Diğer').toString();
      } catch (_) {
        /* Invalid content is excluded by SessionBuilder. */
      }
    }
    final items = [
      for (final task in tasks)
        StudyLibraryItem(
          task,
          subjects[task.id] ?? 'Diğer',
          mistakes.contains(task.id),
          bookmarks.contains(task.id),
        ),
    ];
    items.sort((a, b) {
      final compare = a.subject.compareTo(b.subject);
      return compare != 0 ? compare : a.task.id.compareTo(b.task.id);
    });
    return items;
  });
}
