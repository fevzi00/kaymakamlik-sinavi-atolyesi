import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:data_layer/data_layer.dart';
import 'package:http/testing.dart';
import 'package:kaymakam_app/core/learner_identity.dart';

void main() {
  tearDown(() => LearnerIdentity.current = 'local_user');

  test(
    'expired legacy session keeps identity and existing local records',
    () async {
      final legacy = jsonEncode({
        'expires_at': 1,
        'user': {'id': 'existing-learner'},
      });
      SharedPreferences.setMockInitialValues({
        LearnerIdentity.legacySessionKey: legacy,
      });
      final preferences = await SharedPreferences.getInstance();
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customStatement(
        'INSERT INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
        ['existing-learner', 'saved-card', '{"saved":true}'],
      );
      await LearnerIdentity.restore(preferences);
      expect(LearnerIdentity.current, 'existing-learner');
      expect(preferences.getString(LearnerIdentity.legacySessionKey), legacy);
      final rows = await db
          .customSelect('SELECT user_id, payload FROM local_study_entries')
          .get();
      expect(rows.single.read<String>('user_id'), LearnerIdentity.current);
      expect(rows.single.read<String>('payload'), '{"saved":true}');
      await preferences.remove(LearnerIdentity.legacySessionKey);
      LearnerIdentity.current = 'local_user';
      await LearnerIdentity.restore(preferences);
      expect(LearnerIdentity.current, 'existing-learner');
    },
  );

  test('fresh and malformed session devices keep local identity', () async {
    for (final values in <Map<String, Object>>[
      {},
      {LearnerIdentity.legacySessionKey: 'not-json'},
      {LearnerIdentity.legacySessionKey: '{"user":null}'},
    ]) {
      SharedPreferences.setMockInitialValues(values);
      await LearnerIdentity.restore(await SharedPreferences.getInstance());
      expect(LearnerIdentity.current, 'local_user');
    }
  });

  test('saved identity wins over a different legacy session', () async {
    SharedPreferences.setMockInitialValues({
      LearnerIdentity.preferenceKey: 'kept-owner',
      LearnerIdentity.legacySessionKey: '{"user":{"id":"other-owner"}}',
    });
    await LearnerIdentity.restore(await SharedPreferences.getInstance());
    expect(LearnerIdentity.current, 'kept-owner');
  });

  test(
    'offline sync and event upload never access network or discard queue',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customStatement('''
      INSERT INTO outbox_events
      (id,user_id,object_id,module_type,created_at,duration_ms,is_correct,score,synced)
      VALUES ('event','local_user','existing-item','quiz',1,100,1,1,0)
    ''');
      final client = MockClient(
        (_) async => throw StateError('Unexpected network'),
      );
      addTearDown(client.close);
      final service = SyncService(
        db,
        httpClient: client,
        accessTokenProvider: () async =>
            throw StateError('Unexpected authentication'),
      );
      expect(service.enabled, false);
      expect(await service.sync(), contains('Çevrimdışı'));
      await service.pushEvents();
      expect((await db.select(db.outboxEvents).get()).single.synced, false);
    },
  );
}
