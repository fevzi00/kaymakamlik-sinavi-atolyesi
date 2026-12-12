import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/core/study_library.dart';
import 'package:kaymakam_app/core/study_session_store.dart';
import 'package:kaymakam_app/features/subject/study_library_screen.dart';

void main() {
  late ExamDatabase db;
  late _DelayedLibraryRead reads;
  setUp(() async {
    reads = _DelayedLibraryRead();
    db = ExamDatabase.forTesting(NativeDatabase.memory().interceptWith(reads));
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

  for (final bookmarks in [false, true]) {
    testWidgets(
      '${bookmarks ? 'removing' : 'saving'} a bookmark preserves the library scroll position',
      (tester) async {
        final store = StudySessionStore(db, 'local_user');
        for (var i = 0; i < 40; i++) {
          final suffix = i.toString().padLeft(2, '0');
          final id = 'scroll-$suffix';
          await db
              .into(db.contentObjects)
              .insert(
                ContentObject(
                  id: id,
                  objectType: 'task',
                  kind: 'single_choice',
                  payload:
                      '{"subject":"İdare","prompt":"Kaydırma kaydı $suffix","options":["A","B"],"correctOptionIndex":0}',
                  versionTag: 'v1',
                ),
              );
          if (bookmarks) {
            await store.setBookmark(id, true);
          } else {
            await answer(id, 'local_user', false);
          }
        }
        await tester.pumpWidget(
          MaterialApp(
            home: StudyLibraryScreen(db: db, initiallyBookmarks: bookmarks),
          ),
        );
        await tester.pumpAndSettle();
        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Kaydırma kaydı 18'),
          400,
          scrollable: scrollable,
        );
        final card = find.ancestor(
          of: find.text('Kaydırma kaydı 18'),
          matching: find.byType(Card),
        );
        final button = find.descendant(
          of: card,
          matching: find.byTooltip(
            bookmarks ? 'İşareti kaldır' : 'Soruyu işaretle',
          ),
        );
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        final position = tester.state<ScrollableState>(scrollable).position;
        final offset = position.pixels;
        expect(offset, greaterThan(1000));

        // The write reads bookmarks once; delay the following library refresh
        // so it spans frames, as it does on a slower physical device.
        reads.bookmarkReadsBeforeDelay = 1;
        await tester.tap(button);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();

        expect(position.pixels, closeTo(offset, 1));
        expect((await store.bookmarks()).contains('scroll-18'), !bookmarks);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

class _DelayedLibraryRead extends QueryInterceptor {
  int? bookmarkReadsBeforeDelay;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (bookmarkReadsBeforeDelay != null &&
        statement.contains('local_study_entries') &&
        args.contains('bookmarks')) {
      if (bookmarkReadsBeforeDelay == 0) {
        bookmarkReadsBeforeDelay = null;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      } else {
        bookmarkReadsBeforeDelay = bookmarkReadsBeforeDelay! - 1;
      }
    }
    return executor.runSelect(statement, args);
  }
}
