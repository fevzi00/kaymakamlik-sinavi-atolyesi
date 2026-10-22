import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/core/study_library.dart';
import 'package:kaymakam_app/core/study_session_store.dart';
import 'package:kaymakam_app/features/subject/study_library_screen.dart';

void main() {
  late ExamDatabase db;
  setUp(() async {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
    for (final id in ['one', 'two']) {
      await db
          .into(db.contentObjects)
          .insert(
            ContentObject(
              id: id,
              objectType: 'task',
              kind: 'single_choice',
              payload:
                  '{"subject":"İdare","prompt":"Soru $id","options":["A","B"],"correctOptionIndex":0}',
              versionTag: 'v1',
            ),
          );
    }
  });
  tearDown(() => db.close());
  Future<void> answer(String id, String user, bool correct) =>
      ProgressRepository(db).processEvents([
        LearningEvent(
          id: '$id-$user-$correct',
          user_id: user,
          object_id: id,
          module_type: 'quiz',
          created_at: DateTime.now(),
          duration_ms: 10,
          is_correct: correct,
          score: correct ? 1 : 0,
        ),
      ]);

  test('library isolates learners and removes corrected mistakes without removing bookmarks', () async {
    await answer('one', 'alice', false);
    await answer('two', 'bob', false);
    await StudySessionStore(db, 'alice').setBookmark('one', true);
    await StudySessionStore(db, 'bob').setBookmark('two', true);
    final repo = StudyLibraryRepository(db);
    var alice = await repo.load('alice');
    expect(alice.single.task.id, 'one');
    expect(
      filterStudyLibrary(alice, bookmarks: false, query: 'İDARE').length,
      1,
    );
    expect(
      filterStudyLibrary(alice, bookmarks: true, subject: 'Başka'),
      isEmpty,
    );
    await answer('one', 'alice', true);
    alice = await repo.load('alice');
    expect(filterStudyLibrary(alice, bookmarks: false), isEmpty);
    expect(filterStudyLibrary(alice, bookmarks: true).single.task.id, 'one');
    expect((await repo.load('bob')).single.task.id, 'two');
  });

  testWidgets(
    'selection starts only listed items and does not restore old session UI',
    (tester) async {
      await StudySessionStore(db, 'local_user').setBookmark('one', true);
      await tester.pumpWidget(
        MaterialApp(home: StudyLibraryScreen(db: db, initiallyBookmarks: true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Soru one'), findsOneWidget);
      expect(find.text('Soru two'), findsNothing);
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('1 soruyla çalış'));
      await tester.pumpAndSettle();
      expect(
        find.text('Yalnızca çalışma merkezinde seçtiğin sorular'),
        findsOneWidget,
      );
      expect(find.text('Tüm sorular'), findsNothing);
      await tester.scrollUntilVisible(find.text('Çalışmaya başla'), 300);
      await tester.tap(find.text('Çalışmaya başla'));
      await tester.pumpAndSettle();
      expect(find.text('Soru one'), findsOneWidget);
      expect(find.text('Soru two'), findsNothing);
      expect(find.text('Yarım kalan çalışman var'), findsNothing);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      expect((await db.select(db.userItemStates).get()).single.objectId, 'one');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('removing bookmark refreshes list without deleting content', (
    tester,
  ) async {
    await StudySessionStore(db, 'local_user').setBookmark('one', true);
    await tester.pumpWidget(
      MaterialApp(home: StudyLibraryScreen(db: db, initiallyBookmarks: true)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('İşareti kaldır'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('İşareti kaldır'));
    await tester.pumpAndSettle();
    expect(find.text('Soru one'), findsNothing);
    expect(await StudySessionStore(db, 'local_user').bookmarks(), isEmpty);
    expect((await db.select(db.contentObjects).get()).length, 2);
  });
}
