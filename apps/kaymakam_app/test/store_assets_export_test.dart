// Explicit export harness, excluded from ordinary test runs. No new content or
// fabricated learner history; screenshots use the existing approved app bank.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kaymakam_app/core/bundled_content.dart';
import 'package:kaymakam_app/features/dashboard/app_shell.dart';
import 'package:kaymakam_app/features/dashboard/progress_screen.dart';
import 'package:kaymakam_app/features/mock/mock_catalog_screen.dart';
import 'package:kaymakam_app/features/mock/mock_exam_screen.dart';
import 'package:kaymakam_app/features/mock/prepared_mocks.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/theme/app_theme.dart';
import 'package:kaymakam_app/theme/theme_controller.dart';

void main() {
  test('supplied launcher and Play artwork are opaque square PNGs', () {
    for (final entry in {
      'branding/app-icon.png': 1254,
      'branding/app-icon-full-bleed.png': 1254,
      'branding/play-store-icon.png': 512,
    }.entries) {
      final bytes = File(entry.key).readAsBytesSync();
      expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      final header = ByteData.sublistView(bytes);
      expect(header.getUint32(16), entry.value);
      expect(header.getUint32(20), entry.value);
      expect(bytes[25], 2, reason: 'Opaque RGB PNG; no alpha channel.');
    }
  });

  setUpAll(() async {
    if (!const bool.fromEnvironment('EXPORT_STORE_ASSETS')) return;
    for (final entry in {
      'Roboto': 'C:/dev/flutter/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
      'serif': 'C:/Windows/Fonts/georgia.ttf',
      'MaterialIcons': 'C:/dev/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    }.entries) {
      if (File(entry.value).existsSync()) {
        final loader = FontLoader(entry.key)
          ..addFont(File(entry.value).readAsBytes().then(ByteData.sublistView));
        await loader.load();
      }
    }
  });
  testWidgets('export current store artwork and approved-bank screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'appearance.theme.v1': 'light'});
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = ExamDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await MobileContentPackageStore(db).install(
      MobileContentPackage.parse(
        File(BundledContent.assetPath).readAsStringSync(),
      ),
      expectedInstalledVersion: 0,
    );
    final appearance = ThemeController();
    await appearance.load();
    final membership = MembershipRuntime(
      gateway: const UnavailablePurchaseGateway(),
      demoLimitsEnabled: true,
    );
    final boundary = GlobalKey();
    Future<void> capture(String name, {double scale = 3}) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final bitmap = await render.toImage(pixelRatio: scale);
        final bytes = await bitmap.toByteData(format: ui.ImageByteFormat.png);
        final dir = Directory('../../.local/store/assets');
        await dir.create(recursive: true);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        bitmap.dispose();
      });
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MembershipScope(
          runtime: membership,
          child: ListenableBuilder(
            listenable: appearance,
            builder: (_, _) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: appearance.vibrant
                  ? AppTheme.vibrantTheme
                  : AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: appearance.mode,
              home: AppShell(
                db: db,
                syncService: SyncService(
                  db,
                  accessTokenProvider: () async => null,
                ),
                appearance: appearance,
              ),
            ),
          ),
        ),
      ),
    );
    await capture('01-home-light');
    await tester.tap(find.byTooltip('Koyu temaya geç'));
    await capture('02-home-dark');
    tester.view.physicalSize = const Size(360, 640);
    await capture('12-theme-dark');
    tester.view.physicalSize = const Size(360, 720);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Canlı temaya geç'));
    await capture('03-home-color');
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.text('Çalışma biçimin')),
    );
    await capture('10-learning-modes');
    tester.view.physicalSize = const Size(360, 720);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Açık temaya geç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konular').last);
    await capture('04-subjects');
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -360));
    await capture('11-subject-list');
    tester.view.physicalSize = const Size(360, 720);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Anayasa Hukuku'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anayasa Hukuku'));
    await capture('05-learning');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bugün').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mozaik Atölye'));
    await tester.tap(find.text('Mozaik Atölye'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anayasa Hukuku'));
    await capture('06-mosaic');
    Future<void> showScreen(Widget screen) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MembershipScope(
            runtime: membership,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              home: screen,
            ),
          ),
        ),
      );
    }

    await showScreen(MockCatalogScreen(db: db));
    await capture('07-prepared-mocks');
    await showScreen(
      MockExamScreen(
        db: db,
        blueprint: preparedMockBlueprint(1),
        preparedExamNumber: 1,
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await capture('08-mock-question');
    await showScreen(ProgressScreen(db: db));
    await capture('09-progress');
    await tester.pumpWidget(const SizedBox.shrink());
    membership.dispose();
    appearance.dispose();
    // The supplied icon is built once by update-kaymakam-icons.ps1. Copy it
    // unchanged instead of accidentally exporting the old mosaic mark again.
    await tester.runAsync(() async {
      final dir = Directory('../../.local/store/assets');
      await dir.create(recursive: true);
      await File('branding/play-store-icon.png')
          .copy('${dir.path}/app-icon.png');
    });
    tester.view.physicalSize = const Size(1024, 500);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF2B2B2C),
            body: Padding(
              padding: const EdgeInsets.all(52),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'SERENA ED-TECH',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 15,
                            letterSpacing: 3,
                            color: Color(0xFF88F4FF),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Kaymakamlık\nSınavı Atölyesi',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 52,
                            height: 1.12,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Öğren. Pekiştir. İlerle.',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 23,
                            color: Color(0xFFC9CECD),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Öğrenme modları  ·  Mozaik Atölye  ·  Denemeler',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 15,
                            color: Color(0xFF88F4FF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  const SizedBox(
                    width: 290,
                    height: 290,
                    child: CustomPaint(painter: _MosaicMark()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await capture('feature-graphic', scale: 1);
    await tester.pumpWidget(const SizedBox.shrink());
  }, skip: !const bool.fromEnvironment('EXPORT_STORE_ASSETS'));

  test('export supplied artwork as opaque iOS app icons', () async {
    // Keep the opt-in export working through the same mechanical RGB encoder
    // as Android/store assets. Do not re-render the old vector or add PNG alpha.
    expect(
      Platform.isWindows,
      isTrue,
      reason: 'Run the Windows asset script before an iOS build.',
    );
    final result = await Process.run('powershell.exe', [
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      '-File',
      '../../scripts/update-kaymakam-icons.ps1',
      '-Target',
      'iOS',
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  }, skip: !const bool.fromEnvironment('EXPORT_IOS_ICON'));
}

class _MosaicMark extends CustomPainter {
  const _MosaicMark();
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF2B2B2C),
    );
    final colors = [
      const Color(0xFF88F4FF),
      const Color(0xFFF2F2ED),
      const Color(0xFF1F9CE4),
      const Color(0xFFF2F2ED),
      const Color(0xFFF50057),
      const Color(0xFF88F4FF),
    ];
    final w = s * .235, gap = s * .047, x = s * .1, y = s * .225;
    for (var i = 0; i < 6; i++) {
      final rect = Rect.fromLTWH(
        x + (i % 3) * (w + gap),
        y + (i ~/ 3) * (w + gap),
        w,
        w,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * .036)),
        Paint()..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MosaicMark oldDelegate) => false;
}
