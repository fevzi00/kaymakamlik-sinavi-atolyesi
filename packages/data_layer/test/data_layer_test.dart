import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:data_layer/data_layer.dart';

void main() {
  test(
    'fresh SPL storage has all tables and failed writes roll back',
    () async {
      final db = ExamDatabase.forTesting(
        NativeDatabase.memory(),
        exam: ContentExam.splLevel1,
      );
      addTearDown(db.close);
      expect(await db.select(db.contentObjects).get(), isEmpty);
      expect(await db.select(db.outboxEvents).get(), isEmpty);
      expect(await db.select(db.userItemStates).get(), isEmpty);
      expect(await MobileContentPackageStore(db).installations(), isEmpty);
      await expectLater(
        db.transaction(() async {
          await db.customStatement(
            'INSERT INTO local_study_entries VALUES (?,?,?)',
            ['local', 'bookmarks', '[]'],
          );
          throw StateError('Simulated write failure');
        }),
        throwsStateError,
      );
      expect(
        await db.customSelect('SELECT * FROM local_study_entries').get(),
        isEmpty,
      );
    },
  );
}
