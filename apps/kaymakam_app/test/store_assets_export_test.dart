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
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/theme/app_theme.dart';
import 'package:kaymakam_app/theme/theme_controller.dart';

void main() {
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
    await tester.tap(find.byTooltip('Canlı temaya geç'));
    await capture('03-home-color');
    await tester.tap(find.byTooltip('Açık temaya geç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konular').last);
    await capture('04-subjects');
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
    await tester.pumpWidget(const SizedBox.shrink());
    membership.dispose();
    appearance.dispose();
    tester.view.physicalSize = const Size(512, 512);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: CustomPaint(painter: _MosaicMark()),
        ),
      ),
    );
    await capture('app-icon', scale: 1);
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

  testWidgets('export the existing mosaic mark as iOS app icons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: CustomPaint(painter: _MosaicMark()),
        ),
      ),
    );
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final full = await render.toImage();
      final data = await full.toByteData(format: ui.ImageByteFormat.png);
      full.dispose();
      final source = data!.buffer.asUint8List();
      final dir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
      final sizes = <String, int>{
        'Icon-App-20x20@1x.png': 20,
        'Icon-App-20x20@2x.png': 40,
        'Icon-App-20x20@3x.png': 60,
        'Icon-App-29x29@1x.png': 29,
        'Icon-App-29x29@2x.png': 58,
        'Icon-App-29x29@3x.png': 87,
        'Icon-App-40x40@1x.png': 40,
        'Icon-App-40x40@2x.png': 80,
        'Icon-App-40x40@3x.png': 120,
        'Icon-App-60x60@2x.png': 120,
        'Icon-App-60x60@3x.png': 180,
        'Icon-App-76x76@1x.png': 76,
        'Icon-App-76x76@2x.png': 152,
        'Icon-App-83.5x83.5@2x.png': 167,
        'Icon-App-1024x1024@1x.png': 1024,
      };
      for (final entry in sizes.entries) {
        final codec = await ui.instantiateImageCodec(
          source,
          targetWidth: entry.value,
          targetHeight: entry.value,
        );
        final icon = (await codec.getNextFrame()).image;
        final png = await icon.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/${entry.key}')
            .writeAsBytes(png!.buffer.asUint8List());
        icon.dispose();
        codec.dispose();
      }
    });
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
