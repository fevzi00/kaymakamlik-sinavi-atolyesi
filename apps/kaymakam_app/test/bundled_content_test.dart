import 'dart:convert';
import 'dart:io';

import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/core/bundled_content.dart';
import 'package:kaymakam_app/core/knowledge_flow.dart';
import 'package:kaymakam_app/core/study_session_store.dart';

final raw = File(BundledContent.assetPath).readAsStringSync();
String altered(int version, {bool corrupt = false}) {
  final data = jsonDecode(raw) as Map<String, dynamic>;
  data['version'] = version;
  data.remove('checksum');
  data['checksum'] = corrupt ? '0' * 64 : mobileContentChecksum(data);
  return jsonEncode(data);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExamDatabase db;
  setUp(() => db = ExamDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());
  test('reviewed app asset validates and installs all 3321 approved activities, including 456 reading cards', () async {
    final pack = MobileContentPackage.parse(raw);
    expect(pack.version, 3);
    expect(pack.items.length, 3321);
    expect(pack.countsByMode['flashcard'], 456);
    await BundledContent.install(db);
    expect((await db.select(db.contentObjects).get()).length, 3321);
    expect((await KnowledgeFlowRepository(db).cards()).length, 456);
    final again = await BundledContent.install(db);
    expect(again!.alreadyInstalled, true);
  });
  test('automatic update preserves saved questions, knowledge cards, other content and newer manual versions', () async {
    await BundledContent.install(db, raw: altered(1));
    final id = MobileContentPackage.parse(raw).items
        .firstWhere((i) => (jsonDecode(i.payloadJson) as Map)['production_mode'] == 'flashcard')
        .id;
    await StudySessionStore(db, 'alice').setBookmark(id, true);
    await KnowledgeFlowRepository(db).setSaved('alice', id, true);
    await db
        .into(db.contentObjects)
        .insert(
          const ContentObject(
            id: 'other-package',
            objectType: 'task',
            kind: 'flashcard',
            payload: '{}',
            versionTag: 'other',
          ),
        );
    await BundledContent.install(db);
    expect(await StudySessionStore(db, 'alice').bookmarks(), {id});
    expect(
      (await KnowledgeFlowRepository(db).saved('alice')).containsKey(id),
      true,
    );
    expect((await db.select(db.contentObjects).get()).length, 3322);
    await BundledContent.install(db, raw: altered(4));
    expect(await BundledContent.install(db), isNull);
    expect(
      (await MobileContentPackageStore(db).installations()).single.version,
      4,
    );
  });
  test(
    'corrupt bundled content is rejected without changing installed bank',
    () async {
      await BundledContent.install(db);
      final before = await db.select(db.contentObjects).get();
      await expectLater(
        BundledContent.install(db, raw: altered(5, corrupt: true)),
        throwsFormatException,
      );
      expect(await db.select(db.contentObjects).get(), before);
    },
  );
}
