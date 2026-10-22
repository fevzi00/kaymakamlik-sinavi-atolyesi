import 'dart:async';
import 'dart:io';

import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/core/app_startup.dart';
import 'package:kaymakam_app/features/settings/app_info_screen.dart';

void main() {
  testWidgets(
    'privacy policy is bundled, readable offline and has support details',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyScreen()));
      await tester.runAsync(() async {
        await rootBundle.loadString('assets/legal/privacy-tr.txt');
      });
      await tester.pumpAndSettle();
      expect(find.textContaining('Serena Ed-Tech'), findsOneWidget);
      expect(find.textContaining('fevziucak.dev@gmail.com'), findsOneWidget);
      expect(find.textContaining('24 saatlik'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  test('Android receipt verification is allowed without login callback', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android.permission.INTERNET'));
    expect(manifest, contains('com.android.vending.BILLING'));
    expect(manifest, isNot(contains('auth-callback')));
    expect(manifest, contains('android:usesCleartextTraffic="false"'));
  });
  test(
    'failed first installation does not seed demo content or delete records',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customStatement(
        'INSERT INTO local_study_entries (user_id, entry_key, payload) VALUES (?, ?, ?)',
        ['local_user', 'bookmarks', '["kept"]'],
      );
      await expectLater(
        prepareContent(
          db,
          install: () async => throw const FormatException('broken'),
        ),
        throwsStateError,
      );
      expect(await db.select(db.contentObjects).get(), isEmpty);
      expect(
        (await db.customSelect('SELECT payload FROM local_study_entries').get())
            .single
            .read<String>('payload'),
        '["kept"]',
      );
    },
  );

  test(
    'failed update keeps existing playable bank and returns notice',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final pack = MobileContentPackage.parse(
        File('assets/content/approved-kaymakam.json').readAsStringSync(),
      );
      await MobileContentPackageStore(db)
          .install(pack, expectedInstalledVersion: 0);
      final before = (await db.select(db.contentObjects).get())
          .map((o) => o.id)
          .toSet();
      expect(
        await prepareContent(
          db,
          install: () async => throw StateError('failure'),
        ),
        contains('Mevcut içeriklerinle'),
      );
      expect(
        (await db.select(db.contentObjects).get()).map((o) => o.id).toSet(),
        before,
      );
    },
  );

  testWidgets(
    'startup failure is retryable and does not expose exception details',
    (tester) async {
      var count = 0;
      final pending = Completer<Widget>();
      await tester.pumpWidget(
        StartupGate(
          initialize: () async {
            count++;
            if (count == 1) throw StateError('private_database_path');
            return pending.future;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Uygulama başlatılamadı'), findsOneWidget);
      expect(find.textContaining('private_database_path'), findsNothing);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Yeniden dene'), findsNothing);
      pending.complete(const MaterialApp(home: Text('Ready')));
      await tester.pumpAndSettle();
      expect(find.text('Ready'), findsOneWidget);
      expect(count, 2);
    },
  );

  testWidgets('about screen displays native version and licenses', (
    tester,
  ) async {
    const channel = MethodChannel('kaymakam/app_info');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => {'version': '0.1.0', 'build': '1'},
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await tester.pumpWidget(const MaterialApp(home: AppInfoScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Sürüm 0.1.0 · Derleme 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Açık kaynak lisansları'), 300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Açık kaynak lisansları'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('missing native version plugin does not break about screen', (
    tester,
  ) async {
    const channel = MethodChannel('kaymakam/app_info');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => throw MissingPluginException(),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await tester.pumpWidget(const MaterialApp(home: AppInfoScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Bu platformda sürüm bilgisi alınamadı.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
