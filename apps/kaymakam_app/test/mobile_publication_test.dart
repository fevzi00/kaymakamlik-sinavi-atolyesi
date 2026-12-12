import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart' show Migrator;
import 'package:drift/native.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:kaymakam_app/core/study_session_store.dart';
import 'package:kaymakam_app/features/content/content_packages_screen.dart';
import 'package:kaymakam_app/features/session/task_reference.dart';
import 'package:kaymakam_app/theme/app_theme.dart';

final fixtureRaw = File('../../contracts/fixtures/mobile-package-v1.json')
    .readAsStringSync();
Map<String, dynamic> fixture() =>
    jsonDecode(fixtureRaw) as Map<String, dynamic>;
String signed(Map<String, dynamic> data) {
  data.remove('checksum');
  data['checksum'] = mobileContentChecksum(data);
  return jsonEncode(data);
}

MobileContentPackage nextPackage({
  int version = 3,
  void Function(Map<String, dynamic>)? change,
}) {
  final data = fixture();
  data['version'] = version;
  change?.call(data);
  return MobileContentPackage.parse(signed(data));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExamDatabase db;
  late MobileContentPackageStore store;
  setUp(() {
    db = ExamDatabase.forTesting(NativeDatabase.memory());
    store = MobileContentPackageStore(db);
  });
  tearDown(() async {
    await db.close();
  });

  test('TypeScript fixture parses all six modes and verifies the identical SHA-256', () {
    final pack = MobileContentPackage.parse(fixtureRaw);
    expect(pack.version, 2);
    expect(pack.items.length, 6);
    expect(pack.countsByMode.keys.toSet(), {
      'quiz',
      'compass',
      'trueFalse',
      'fillBlank',
      'flashcard',
      'recall',
    });
    expect(pack.checksum, fixture()['checksum']);
    expect(pack.premiumCount, 0);
  });

  test('untrusted packages reject bad checksums, backups, empty snapshots and structural errors before writes', () async {
    final invalid = fixture()..['checksum'] = '0' * 64;
    expect(
      () => MobileContentPackage.parse(jsonEncode(invalid)),
      throwsFormatException,
    );
    expect(
      () => MobileContentPackage.parse(
        '{"format":"editorial-review-package-v1"}',
      ),
      throwsFormatException,
    );
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (p) => p['exam'] = 'yokdil',
      (p) => p['version'] = 0,
      (p) => p['version'] = 1.5,
      (p) => p['items'] = [],
      (p) => p['extra'] = 'unexpected',
      (p) => p['items'][0]['id'] = 'foreign-id',
      (p) => p['items'].add(p['items'][0]),
      (p) => p['items'][0]['payload']['source']['checked_at'] = '2026-02-30',
      (p) => p['items'][0]['payload']['access'] = 'public',
      (p) => p['items'][0]['payload']['difficulty'] = 4,
      (p) => p['items'][0]['payload']['learning_objective'] = '',
      (p) => p['items']
          .firstWhere((i) => i['kind'] == 'single_choice')['payload']['options']
          .removeLast(),
      (p) => p['items'].firstWhere(
        (i) => i['kind'] == 'single_choice',
      )['payload']['correct'] = 'Z',
      (p) => p['items'].firstWhere(
        (i) => i['kind'] == 'flashcard',
      )['payload']['production_mode'] = 'quiz',
      (p) => p['items'].firstWhere(
        (i) => i['kind'] == 'true_false',
      )['payload']['is_true'] = 'true',
      (p) =>
          p['items'].firstWhere(
            (i) => i['kind'] == 'fill_blank',
          )['payload']['distractors'][0] = p['items'].firstWhere(
            (i) => i['kind'] == 'fill_blank',
          )['payload']['blanks'][0]['answers'][0],
    ]) {
      final p = fixture();
      mutate(p);
      expect(
        () => MobileContentPackage.parse(signed(p)),
        throwsFormatException,
      );
    }
    expect(await db.select(db.contentObjects).get(), isEmpty);
    expect(await store.installations(), isEmpty);
    expect(
      () => MobileContentPackage.parse(' ' * (mobilePackageMaxBytes + 1)),
      throwsFormatException,
    );
  });

  test('preview is read-only and install is repeat-safe with persistent version metadata', () async {
    final pack = MobileContentPackage.parse(fixtureRaw);
    final preview = await store.preview(pack);
    expect(preview.added, 6);
    expect(preview.installedVersion, 0);
    expect(await db.select(db.contentObjects).get(), isEmpty);
    await store.install(pack, expectedInstalledVersion: 0);
    final first = (await store.installations()).single;
    expect(first.version, 2);
    expect(first.itemCount, 6);
    final second = await store.install(pack, expectedInstalledVersion: 2);
    expect(second.alreadyInstalled, isTrue);
    expect(second.unchanged, 6);
    expect((await store.installations()).single.installedAt, first.installedAt);
  });

  test('six authored modes stay separate in sessions, counts and workshop; source information survives saved sessions', () async {
    await store.install(
      MobileContentPackage.parse(fixtureRaw),
      expectedInstalledVersion: 0,
    );
    final builder = SessionBuilder(db);
    final counts = await builder.countBySubject(
      type: SessionType.mockQuiz,
      userId: 'learner',
    );
    for (final mode in kaymakamLearningModes) {
      expect(counts['Ekonomi']![mode], 1);
      final tasks = await builder.buildSession(
        type: SessionType.mockQuiz,
        userId: 'learner',
        learningMode: mode,
        subjectId: 'Ekonomi',
        topicId: 'topic-costs',
      );
      expect(tasks.length, 1);
      expect(tasks.single.authoredMode, mode.name);
      expect(tasks.single.difficulty, isNotNull);
      expect(tasks.single.sourceReference, isNotEmpty);
      expect(taskReference(tasks.single), isNot(contains('Kaynak:')));
      expect(taskReference(tasks.single), isNot(contains('https://')));
      final saved = SavedStudySession(
        subject: 'Ekonomi',
        mode: 'mockQuiz',
        tasks: tasks,
        learningMode: mode,
      );
      final roundtrip = SavedStudySession.fromJson(saved.toJson());
      expect(roundtrip.tasks.single.authoredMode, mode.name);
      expect(roundtrip.tasks.single.topic, tasks.single.topic);
      expect(
        roundtrip.tasks.single.sourceLocation,
        tasks.single.sourceLocation,
      );
    }
    expect(
      await builder.buildSession(
        type: SessionType.mockQuiz,
        topicId: 'missing',
      ),
      isEmpty,
    );
    final pool = await builder.buildSession(type: SessionType.mockQuiz);
    expect(workshopMissing(pool, WorkshopLevel.medium).toSet(), workshopOrder.toSet());
    // A fixture's real authored levels are preserved; use a separate test-only
    // all-medium snapshot to verify a complete six-mode workshop.
    await store.install(
      nextPackage(
        change: (p) {
          for (final item in p['items']) {
            item['payload']['difficulty'] = 2;
          }
        },
      ),
      expectedInstalledVersion: 2,
    );
    final completePool = await builder.buildSession(type: SessionType.mockQuiz);
    expect(workshopMissing(completePool, WorkshopLevel.medium).toSet(), workshopOrder.toSet());
    expect(() => buildWorkshop(completePool, WorkshopLevel.medium), throwsStateError);
  });

  test('an update removes only its own active questions and preserves every learner record and other content', () async {
    final initial = MobileContentPackage.parse(fixtureRaw);
    await store.install(initial, expectedInstalledVersion: 0);
    final id = initial.items.first.id;
    final states = UserItemState(
      id: 'state-1',
      userId: 'learner',
      objectId: id,
      masteryScore: 0.8,
      consecutiveCorrects: 3,
      updatedAt: DateTime.utc(2026, 10, 12),
      nextReviewAt: DateTime.utc(2026, 10, 13),
    );
    await db.into(db.userItemStates).insert(states);
    final event = OutboxEvent(
      id: 'event-1',
      userId: 'learner',
      objectId: id,
      moduleType: 'quiz',
      createdAt: DateTime.utc(2026, 10, 12),
      durationMs: 100,
      isCorrect: true,
      score: 1,
      synced: false,
    );
    await db.into(db.outboxEvents).insert(event);
    final storedStates = await db.select(db.userItemStates).get();
    final storedEvents = await db.select(db.outboxEvents).get();
    final personal = StudySessionStore(db, 'learner');
    await personal.setBookmark(id, true);
    final task = (await SessionBuilder(
      db,
    ).buildSession(type: SessionType.mockQuiz, allowedIds: {id})).single;
    await personal.save(
      SavedStudySession(subject: 'Ekonomi', mode: 'mockQuiz', tasks: [task]),
    );
    await db.customStatement('INSERT INTO local_study_entries VALUES (?,?,?)', [
      'learner',
      'workshop-history',
      '[{"points":40}]',
    ]);
    final personalRows = await db
        .customSelect('SELECT * FROM local_study_entries ORDER BY entry_key')
        .get();
    await db
        .into(db.contentObjects)
        .insert(
          ContentObject(
            id: 'demo',
            objectType: 'task',
            kind: 'true_false',
            payload: '{"statement":"Demo","is_true":true,"subject":"Demo"}',
            versionTag: 'v1_local',
          ),
        );
    final other = nextPackage(
      change: (p) {
        p['package_id'] = 'kaymakam-other';
        for (final i in p['items']) {
          i['id'] = (i['id'] as String).replaceFirst(
            'pub:kaymakam-fixture:',
            'pub:kaymakam-other:',
          );
        }
      },
    );
    await store.install(other, expectedInstalledVersion: 0);
    final next = nextPackage(
      change: (p) {
        p['items'].removeAt(0);
        p['items'][0]['payload']['explanation'] = 'Editörün güncel açıklaması.';
      },
    );
    final preview = await store.preview(next);
    expect(preview.removed, 1);
    expect(preview.updated, 1);
    expect(preview.unchanged, 4);
    await store.install(next, expectedInstalledVersion: 2);
    expect(await db.select(db.contentObjects).get(), hasLength(12));
    expect(
      await (db.select(db.contentObjects)..where((t) => t.id.equals(id))).get(),
      isEmpty,
    );
    expect(await db.select(db.userItemStates).get(), storedStates);
    expect(await db.select(db.outboxEvents).get(), storedEvents);
    expect(await personal.bookmarks(), {id});
    expect((await personal.load())!.tasks.single.id, id);
    expect(
      (await db
              .customSelect(
                'SELECT * FROM local_study_entries ORDER BY entry_key',
              )
              .get())
          .map((r) => r.data),
      personalRows.map((r) => r.data),
    );
    expect((await store.installations()).map((i) => i.packageId).toSet(), {
      'kaymakam-fixture',
      'kaymakam-other',
    });
    await store.install(nextPackage(version: 4), expectedInstalledVersion: 3);
    expect(await db.select(db.userItemStates).get(), storedStates);
    expect(await personal.bookmarks(), {id});
  });

  test('older, conflicting same-version and stale-preview installs cannot overwrite committed content', () async {
    await store.install(
      MobileContentPackage.parse(fixtureRaw),
      expectedInstalledVersion: 0,
    );
    final before = await db.select(db.contentObjects).get();
    await expectLater(
      store.install(nextPackage(version: 1), expectedInstalledVersion: 2),
      throwsFormatException,
    );
    await expectLater(
      store.install(
        nextPackage(
          version: 2,
          change: (p) =>
              p['items'][0]['payload']['explanation'] = 'Farklı sürüm verisi.',
        ),
        expectedInstalledVersion: 2,
      ),
      throwsFormatException,
    );
    expect(await db.select(db.contentObjects).get(), before);
    await store.install(nextPackage(), expectedInstalledVersion: 2);
    await expectLater(
      store.install(nextPackage(version: 4), expectedInstalledVersion: 2),
      throwsFormatException,
    );
    expect((await store.installations()).single.version, 3);
  });

  test(
    'ID conflicts and database write failures roll back the whole snapshot',
    () async {
      final pack = MobileContentPackage.parse(fixtureRaw);
      await db
          .into(db.contentObjects)
          .insert(
            ContentObject(
              id: pack.items.first.id,
              objectType: 'task',
              kind: 'true_false',
              payload: '{}',
              versionTag: 'foreign',
            ),
          );
      await expectLater(
        store.install(pack, expectedInstalledVersion: 0),
        throwsFormatException,
      );
      expect(await db.select(db.contentObjects).get(), hasLength(1));
      expect(await store.installations(), isEmpty);
      await (db.delete(
        db.contentObjects,
      )..where((t) => t.versionTag.equals('foreign'))).go();
      await store.install(pack, expectedInstalledVersion: 0);
      final before = await db.select(db.contentObjects).get();
      await db.customStatement(
        "CREATE TRIGGER reject_package_write BEFORE INSERT ON local_content_packages BEGIN SELECT RAISE(ABORT,'test fault'); END",
      );
      await expectLater(
        store.install(
          nextPackage(change: (p) => p['items'].removeAt(0)),
          expectedInstalledVersion: 2,
        ),
        throwsA(anything),
      );
      expect(await db.select(db.contentObjects).get(), before);
      expect((await store.installations()).single.version, 2);
    },
  );

  test('premium content imports metadata but fails closed in all study pools and summary counts', () async {
    final premium = nextPackage(
      change: (p) {
        for (final item in p['items']) {
          item['payload']['access'] = 'premium';
        }
      },
    );
    expect(premium.premiumCount, 6);
    await store.install(premium, expectedInstalledVersion: 0);
    expect(await db.select(db.contentObjects).get(), hasLength(6));
    expect(
      await SessionBuilder(db).buildSession(type: SessionType.mockQuiz),
      isEmpty,
    );
    expect((await StudySummaryRepository(db).load('learner')).total, 0);
  });

  test('v3-to-v4 migration adds only package storage and preserves old study/content data', () async {
    await db
        .into(db.contentObjects)
        .insert(
          ContentObject(
            id: 'existing',
            objectType: 'task',
            kind: 'true_false',
            payload: '{}',
            versionTag: 'v1_local',
          ),
        );
    await StudySessionStore(db, 'learner').setBookmark('existing', true);
    await db.customStatement('DROP TABLE local_content_packages');
    await db.migration.onUpgrade(Migrator(db), 3, 4);
    expect(await store.installations(), isEmpty);
    expect(await db.select(db.contentObjects).get(), hasLength(1));
    expect(await StudySessionStore(db, 'learner').bookmarks(), {'existing'});
  });

  test('legacy cloud synchronization preserves local packages and rejects their reserved identities', () async {
    SharedPreferences.setMockInitialValues({});
    await store.install(
      MobileContentPackage.parse(fixtureRaw),
      expectedInstalledVersion: 0,
    );
    await db
        .into(db.contentObjects)
        .insert(
          ContentObject(
            id: 'old-cloud',
            objectType: 'task',
            kind: 'true_false',
            payload: '{}',
            versionTag: 'old',
          ),
        );
    var cloudVersion = 'cloud-1';
    var cloudItems = [
      {
        'id': 'new-cloud',
        'object_type': 'task',
        'kind': 'true_false',
        'payload': {
          'statement': 'Bulut sorusu',
          'is_true': true,
          'subject': 'Bulut',
        },
      },
    ];
    final client = MockClient((request) async {
      if (request.url.path.endsWith('content_releases')) {
        return http.Response(
          jsonEncode([
            {
              'manifest': {
                'version_tag': cloudVersion,
                'file_url': 'https://test.invalid/snapshot',
              },
            },
          ]),
          200,
        );
      }
      return http.Response.bytes(
        GZipEncoder().encode(utf8.encode(jsonEncode({'items': cloudItems}))),
        200,
      );
    });
    addTearDown(client.close);
    final sync = SyncService(
      db,
      httpClient: client,
      supabaseRestUrl: 'https://test.invalid/rest/v1',
      anonKey: 'test-key',
    );
    expect(await sync.sync(), contains('Successfully synced'));
    expect(await db.select(db.contentObjects).get(), hasLength(7));
    expect((await store.installations()).single.version, 2);
    expect(
      (await store.preview(MobileContentPackage.parse(fixtureRaw)))
          .alreadyInstalled,
      true,
    );
    final before = await db.select(db.contentObjects).get();
    cloudVersion = 'cloud-2';
    cloudItems = [
      {
        'id': MobileContentPackage.parse(fixtureRaw).items.first.id,
        'object_type': 'task',
        'kind': 'true_false',
        'payload': {'statement': 'İzinsiz üzerine yazma', 'is_true': true},
      },
    ];
    expect(await sync.sync(), contains('no data changed'));
    expect(await db.select(db.contentObjects).get(), before);
    expect(
      (await SharedPreferences.getInstance()).getString(
        'current_release_version',
      ),
      'cloud-1',
    );
  });

  testWidgets(
    'file selection previews without writing; only explicit upload commits content',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ContentPackagesScreen(
            db: db,
            chooseFile: () async => fixtureRaw,
          ),
        ),
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 80));
      });
      await tester.pump();
      await tester.tap(find.text('Dosya seç'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(find.text('Yükleme önizlemesi'), findsOneWidget);
      expect(await db.select(db.contentObjects).get(), isEmpty);
      await tester.ensureVisible(find.text('Paketi yükle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paketi yükle'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(await db.select(db.contentObjects).get(), hasLength(6));
      expect(find.textContaining('v2 yüklendi.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'an invalid file clears the previous preview and cannot install old content',
    (tester) async {
      var content = fixtureRaw;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ContentPackagesScreen(db: db, chooseFile: () async => content),
        ),
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      });
      await tester.pump();
      await tester.tap(find.text('Dosya seç'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(find.text('Yükleme önizlemesi'), findsOneWidget);
      content = 'not json';
      await tester.ensureVisible(find.text('Dosya seç'));
      await tester.tap(find.text('Dosya seç'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 80));
      });
      await tester.pump();
      expect(find.text('Paketi yükle'), findsNothing);
      expect(await db.select(db.contentObjects).get(), isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
