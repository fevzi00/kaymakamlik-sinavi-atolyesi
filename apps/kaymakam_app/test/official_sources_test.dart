import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/features/settings/official_sources_screen.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:core/core.dart';
import 'package:kaymakam_app/theme/app_theme.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _UnavailableBrowser extends UrlLauncherPlatform {
  @override
  get linkDelegate => null;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async => false;
}

void main() {
  testWidgets('source directory fits three themes and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (const bool.fromEnvironment('EXPORT_SOURCE_PROOF')) {
      await tester.runAsync(() async {
        final loader = FontLoader('Roboto')
          ..addFont(
            File(
              'C:/dev/flutter/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
            ).readAsBytes().then(ByteData.sublistView),
          );
        await loader.load();
      });
    }
    for (final theme in [
      AppTheme.lightTheme,
      AppTheme.darkTheme,
      AppTheme.vibrantTheme,
    ]) {
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: const OfficialSourcesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (const bool.fromEnvironment('EXPORT_SOURCE_PROOF')) {
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final bitmap = await render.toImage(pixelRatio: 2);
          final bytes = await bitmap.toByteData(format: ui.ImageByteFormat.png);
          final dir = Directory('../../.local/store/proofs');
          await dir.create(recursive: true);
          await File(
            '${dir.path}/sources-${theme.colorScheme.primary.toARGB32()}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          bitmap.dispose();
        });
      }
      await tester.scrollUntilVisible(
        find.text('Kişisel Verileri Koruma Kurumu'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    }
  });
  test(
    'source links reject unsafe schemes, hosts, credentials and local files',
    () {
      expect(
        sourceLinks(
          'C:/private.pdf file:///private.pdf http://www.osym.gov.tr javascript:alert(1)',
        ),
        isEmpty,
      );
      expect(
        sourceLinks(
          'https://osym.gov.tr.evil.test/ https://x@www.osym.gov.tr/ https://www.osym.gov.tr:444/',
        ),
        isEmpty,
      );
      expect(
        sourceLinks('https://www.anayasa.gov.tr/tr/mevzuat/anayasa/ · m.123'),
        [Uri.parse('https://www.anayasa.gov.tr/tr/mevzuat/anayasa/')],
      );
    },
  );

  test(
    'directory covers each subject without claiming item-level verification',
    () {
      expect(officialSources.length, 10);
      for (final source in officialSources) {
        expect(sourceLinks(source.url), [Uri.parse(source.url)]);
      }
      final listing = File('../../docs/play-store-listing.md')
          .readAsStringSync();
      for (final source in officialSources) {
        expect(listing, contains(source.url));
      }
      final bank = jsonDecode(
        File('assets/content/approved-kaymakam.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final item in bank['items'] as List) {
        final location =
            (item['payload']['source']?['location'] as String?) ?? '';
        if (location.contains('https://')) {
          expect(sourceLinks(location), isNotEmpty, reason: item['id']);
        }
      }
      final description = listing
          .split('## Tam açıklama\n\n')
          .last
          .split('\n## Mağaza alanları')
          .first
          .trim();
      expect(description.length, lessThanOrEqualTo(4000));
    },
  );

  testWidgets('sources open without premium or login and links stay copyable', (
    tester,
  ) async {
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = _UnavailableBrowser();
    addTearDown(() => UrlLauncherPlatform.instance = previous);
    await tester.pumpWidget(const MaterialApp(home: OfficialSourcesScreen()));
    expect(find.text(governmentDisclaimer), findsOneWidget);
    expect(find.text('https://www.osym.gov.tr/'), findsOneWidget);
    await tester.tap(find.text('Kaynağı aç').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tarayıcı açılamadı.'), findsOneWidget);
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.tap(find.text('Kopyala').first);
    await tester.pumpAndSettle();
    expect(
      calls.singleWhere((c) => c.method == 'Clipboard.setData').arguments,
      {'text': 'https://www.osym.gov.tr/'},
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('question source button preserves the original reference', (
    tester,
  ) async {
    final task = SessionTask(
      id: 'existing',
      task: const TaskTrueFalse(statement: 'Test', is_true: true),
      sourceTitle: 'Anayasa',
      sourceLocation: 'https://anayasa.gov.tr/tr/mevzuat/anayasa/ · m.123',
      sourceReference: 'Anayasa m.123',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(actions: [OfficialSourcesButton(task: task)]),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Resmî kaynaklar'));
    await tester.pumpAndSettle();
    expect(find.text('Bu sorunun kaynak kaydı'), findsOneWidget);
    expect(find.text('Anayasa m.123'), findsOneWidget);
    expect(find.text('Sorunun dayanak bağlantısı'), findsOneWidget);
  });
}
