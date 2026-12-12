import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:data_layer/data_layer.dart';
import 'package:kaymakam_app/core/study_backup.dart';

void main() {
  late ExamDatabase db;
  setUp(() async {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
    for (final owner in ['local_user', 'other']) {
      await db.customStatement(
        'INSERT INTO local_study_entries VALUES (?,?,?)',
        [owner, 'bookmarks', '["existing-id"]'],
      );
      await db.customStatement(
        '''INSERT INTO outbox_events
        (id,user_id,object_id,module_type,created_at,duration_ms,is_correct,score,synced)
        VALUES (?,?, 'existing-id','quiz',1,100,1,1,0)''',
        ['$owner-event', owner],
      );
      await db.customStatement(
        '''INSERT INTO user_item_states
        (id,user_id,object_id,mastery_score,consecutive_corrects,updated_at)
        VALUES (?,?, 'existing-id',0.5,1,1)''',
        ['$owner-state', owner],
      );
    }
  });
  tearDown(() => db.close());

  test('round trip restores only current owner, no secrets or content bank exported', () async {
    final backup = StudyBackup(db, 'local_user');
    final raw = await backup.export();
    expect(raw, isNot(contains('other-event')));
    expect(jsonDecode(raw)['events'], hasLength(1));
    await db.customStatement(
      "UPDATE local_study_entries SET payload='[]' WHERE user_id='local_user'",
    );
    await backup.restore(raw);
    final rows = await db
        .customSelect('SELECT * FROM local_study_entries')
        .get();
    expect(rows, hasLength(2));
    expect(
      rows.every((r) => r.read<String>('payload') == '["existing-id"]'),
      true,
    );
    expect(await db.select(db.outboxEvents).get(), hasLength(2));
    expect(await db.select(db.userItemStates).get(), hasLength(2));
    expect(await backup.export(), isNot(contains('access_token')));
  });

  test(
    'wrong owner, malformed JSON and conflicting IDs preserve database',
    () async {
      final backup = StudyBackup(db, 'local_user');
      final original =
          jsonDecode(await backup.export()) as Map<String, dynamic>;
      for (final raw in [
        'invalid',
        jsonEncode({...original, 'owner': 'other'}),
        jsonEncode({...original, 'format': 'spl-level-1-study-backup'}),
        jsonEncode({
          ...original,
          'events': [
            {...original['events'][0] as Map, 'id': 'other-event'},
          ],
        }),
        jsonEncode({
          ...original,
          'entries': [
            {'key': 'bookmarks', 'payload': 'invalid'},
          ],
        }),
      ]) {
        await expectLater(backup.restore(raw), throwsA(isA<FormatException>()));
        expect(await db.select(db.outboxEvents).get(), hasLength(2));
        expect(
          await db.customSelect('SELECT * FROM local_study_entries').get(),
          hasLength(2),
        );
      }
    },
  );
}
