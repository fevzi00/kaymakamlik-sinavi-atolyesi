import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/native.dart';
import 'package:core/core.dart';
import 'package:learning_progress/learning_progress.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:kaymakam_app/theme/app_theme.dart';
import 'package:kaymakam_app/theme/theme_controller.dart';
import 'package:kaymakam_app/theme/mode_symbol.dart';
import 'package:kaymakam_app/features/dashboard/app_shell.dart';
import 'package:kaymakam_app/features/dashboard/dashboard_screen.dart';
import 'package:kaymakam_app/core/bundled_content.dart';
import 'package:kaymakam_app/features/membership/membership_runtime.dart';
import 'package:kaymakam_app/features/membership/purchase_controller.dart';
import 'package:kaymakam_app/features/membership/membership_screen.dart';
import 'package:kaymakam_app/features/membership/premium_welcome.dart';
import 'package:kaymakam_app/features/membership/play_purchase_gateway.dart';

// UI fixture only: no store connection, transaction or content generation.
class PreviewStore implements PurchaseGateway {
  @override
  bool get configured => true;
  @override
  Future<List<StoreOffer>> offers() async => const [
    StoreOffer(
      fullAccessProductId,
      'Tam Erişim',
      '₺499,00',
      'Tek seferlik ödeme · Abonelik değildir.',
    ),
  ];
  @override
  Future<List<VerifiedPurchase>> restore(String owner) async => [];
  @override
  Future<CheckoutResult> buy(String id, String owner) async =>
      throw StateError('Preview must never reach checkout');
}

void main() {
  test('shared press colors cover every standard button and remain disabled safely', () {
    for (final theme in [
      AppTheme.lightTheme,
      AppTheme.darkTheme,
      AppTheme.vibrantTheme,
    ]) {
      expect(theme.splashFactory, InkRipple.splashFactory);
      expect(theme.splashColor.a, greaterThan(0));
      for (final stateColor in [
        theme.filledButtonTheme.style!.overlayColor!,
        theme.elevatedButtonTheme.style!.overlayColor!,
        theme.outlinedButtonTheme.style!.overlayColor!,
        theme.textButtonTheme.style!.overlayColor!,
        theme.iconButtonTheme.style!.overlayColor!,
        theme.navigationBarTheme.overlayColor!,
      ]) {
        expect(stateColor.resolve({WidgetState.pressed})!.a, greaterThan(0));
        expect(
          stateColor.resolve({WidgetState.disabled, WidgetState.pressed}),
          Colors.transparent,
        );
      }
      expect(
        theme.chipTheme.color!.resolve({WidgetState.pressed}),
        isNot(theme.chipTheme.color!.resolve({})),
      );
    }
  });
  test('peach appearance retains readable text on colorful surfaces', () {
    final theme = AppTheme.vibrantTheme;
    final c = theme.colorScheme;
    expect(c.surface, const Color(0xFFFFE4D4));
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x < y ? x : y) + .05);
    }

    for (final surface in [
      c.surface,
      c.surfaceContainerLow,
      ...theme.extension<ModeTilePalette>()!.colors,
    ]) {
      expect(contrast(c.onSurface, surface), greaterThanOrEqualTo(4.5));
    }
    expect(contrast(c.primary, c.surface), greaterThanOrEqualTo(4.5));
    expect(contrast(c.onSurfaceVariant, c.surface), greaterThanOrEqualTo(4.5));
    expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
    expect(AppTheme.lightTheme.extension<ModeTilePalette>(), isNull);
    expect(AppTheme.darkTheme.extension<ModeTilePalette>(), isNull);
  });
  setUpAll(() async {
    // Local preview fonts only; no system font is copied into the app bundle.
    if (Platform.isWindows) {
      final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? 'C:/dev/flutter';
      final materialFonts = '$flutterRoot/bin/cache/artifacts/material_fonts';
      for (final entry in {
        'Roboto': '$materialFonts/roboto-regular.ttf',
        'serif': 'C:/Windows/Fonts/georgia.ttf',
        'MaterialIcons': '$materialFonts/materialicons-regular.otf',
      }.entries) {
        if (await File(entry.value).exists()) {
          final loader = FontLoader(entry.key)
            ..addFont(
              File(entry.value)
                  .readAsBytes()
                  .then((bytes) => ByteData.sublistView(bytes)),
            );
          await loader.load();
        }
      }
    }
  });
  test('theme preference persists independently of device default', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ThemeController();
    await first.load();
    expect(first.mode, ThemeMode.system);
    await first.toggle(Brightness.light);
    final next = ThemeController();
    await next.load();
    expect(next.mode, ThemeMode.dark);
    first.dispose();
    next.dispose();
  });

  test(
    'streak includes yesterday until today ends and breaks across a missed day',
    () async {
      final db = ExamDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      for (var day = 1; day <= 4; day++) {
        await OutboxRepository(db).saveEvents([
          LearningEvent(
            id: 'day$day',
            user_id: 'u',
            object_id: 'q',
            module_type: 'quiz',
            created_at: DateTime(2026, 10, day),
            duration_ms: 1,
            is_correct: true,
            score: 1,
          ),
        ]);
      }
      final repo = StudySummaryRepository(db);
      expect((await repo.load('u', at: DateTime(2026, 10, 4, 12))).streak, 4);
      expect((await repo.load('u', at: DateTime(2026, 10, 5, 12))).streak, 4);
      expect((await repo.load('u', at: DateTime(2026, 10, 6, 12))).streak, 0);
      expect(
        (await repo.load('other', at: DateTime(2026, 10, 4, 12))).streak,
        0,
      );
    },
  );

  testWidgets('editorial shell renders both themes and all four destinations', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'appearance.theme.v1': 'light'});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = ExamDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now();
    await db
        .into(db.contentObjects)
        .insert(
          const ContentObject(
            id: 'q',
            objectType: 'task',
            kind: 'single_choice',
            payload: '{"subject":"Anayasa Hukuku","prompt":"Örnek soru","options":["A","B"],"correctOptionIndex":0}',
            versionTag: 'v1',
          ),
        );
    for (var i = 0; i < 4; i++) {
      await OutboxRepository(db).saveEvents([
        LearningEvent(
          id: 'e$i',
          user_id: 'local_user',
          object_id: 'q',
          module_type: 'quiz',
          created_at: DateTime(now.year, now.month, now.day - i),
          duration_ms: 1,
          is_correct: true,
          score: 1,
        ),
      ]);
    }
    final appearance = ThemeController();
    await appearance.load();
    final boundary = GlobalKey();
    final sync = SyncService(db, accessTokenProvider: () async => null);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ListenableBuilder(
          listenable: appearance,
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: appearance.vibrant
                ? AppTheme.vibrantTheme
                : AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appearance.mode,
            home: AppShell(db: db, syncService: sync, appearance: appearance),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ModeSymbol), findsNWidgets(6));
    expect(find.text('Kaymakamlık Sınavı Atölyesi'), findsOneWidget);
    expect(find.textContaining('BUGÜN'), findsNothing);
    expect(find.text('Bugünün sayfasını birlikte açalım.'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Deneme atölyesi')).dy,
      greaterThan(tester.getBottomLeft(find.text('Mozaik Atölye')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Deneme atölyesi')).dy,
      lessThan(tester.getTopLeft(find.text('Çalışma biçimin')).dy),
    );
    final grid = tester.widget<GridView>(
      find.byKey(const ValueKey('six-mode-grid')),
    );
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      3,
    );
    Future<void> capture(String name) async {
      await tester.pumpAndSettle();
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final directory = Directory('build/design-review');
        await directory.create(recursive: true);
        await File('${directory.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture('home-light');
    await tester.tap(find.text('Konular').last);
    await tester.pumpAndSettle();
    await capture('subjects-light');
    await tester.tap(find.text('Bugün').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Koyu temaya geç'));
    await tester.pumpAndSettle();
    expect(appearance.mode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(AppShell))).scaffoldBackgroundColor,
      const Color(0xFF2B2B2C),
    );
    await capture('home-dark');
    for (final label in ['Konular', 'Çalışma merkezim', 'İlerlemem', 'Bugün']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (label == 'Çalışma merkezim') await capture('library-dark');
      if (label == 'İlerlemem') {
        await tester.scrollUntilVisible(
          find.text('Mozaik puanlarım'),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await capture('progress-dark');
      }
      if (label == 'Konular') {
        await capture('subjects-dark');
        await tester.ensureVisible(find.text('Anayasa Hukuku'));
        await tester.tap(find.text('Anayasa Hukuku'));
        await tester.pumpAndSettle();
        await capture('question-dark');
        await tester.tap(find.text('B'));
        await tester.pumpAndSettle();
        await capture('feedback-dark');
        await tester.tap(find.text('Devam et'));
        await tester.pumpAndSettle();
        await capture('result-dark');
          await tester.scrollUntilVisible(
            find.text('Çalışmaya devam et'),
            180,
            scrollable: find.byType(Scrollable).first,
          );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Çalışmaya devam et'));
        await tester.pumpAndSettle();
      }
    }
    await tester.tap(find.byTooltip('Canlı temaya geç'));
    await tester.pumpAndSettle();
    expect(appearance.vibrant, true);
    await capture('home-vibrant');
    await tester.scrollUntilVisible(
      find.text('Mozaik Atölye'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Mozaik Atölye'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anayasa Hukuku'));
    await tester.pumpAndSettle();
    await capture('workshop-levels-vibrant');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Deneme atölyesi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Deneme atölyesi'));
    await tester.pumpAndSettle();
    await capture('mock-catalog-vibrant');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    appearance.dispose();
  });

  testWidgets('six equal tiles fit narrow screens and enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    LearningMode? chosen;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(
            body: NotebookHome(
              summary: const StudySummary(0, 0, []),
              onMode: (m) => chosen = m,
              onStart: null,
              onProgress: () {},
              onLibrary: () {},
              onSync: () {},
            ),
          ),
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Karar\npusulası'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Karar\npusulası'));
    expect(chosen, LearningMode.compass);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'welcome offer fits all themes and large text; exports previews',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      for (final scale in [1.0, 1.5, 2.0]) {
        tester.view.physicalSize = scale == 1
            ? const Size(390, 844)
            : const Size(320, 640);
        for (final entry in {
          'light': AppTheme.lightTheme,
          'dark': AppTheme.darkTheme,
          'vibrant': AppTheme.vibrantTheme,
        }.entries) {
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: MaterialApp(
                key: ValueKey('welcome-${entry.key}-$scale'),
                debugShowCheckedModeBanner: false,
                theme: entry.value,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: FilledButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => const PremiumWelcomeDialog(
                            storePrice: '499,00 TL',
                          ),
                        ),
                        child: const Text('Open'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await render.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final directory = Directory('build/design-review');
            await directory.create(recursive: true);
            await File(
              '${directory.path}/premium-welcome-${entry.key}-$scale.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
          await tester.scrollUntilVisible(find.text('Ücretsiz devam et'), 180);
          await tester.tap(find.text('Ücretsiz devam et'));
          await tester.pumpAndSettle();
          expect(find.byType(PremiumWelcomeDialog), findsNothing);
          expect(tester.takeException(), isNull);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'purchase page fits three themes and enlarged text with safe checkout',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final runtime = MembershipRuntime(
        gateway: PreviewStore(),
        demoLimitsEnabled: true,
      );
      addTearDown(runtime.dispose);
      await runtime.refresh();
      final boundary = GlobalKey();
      Future<void> capture(String name) async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final directory = Directory('build/design-review');
          await directory.create(recursive: true);
          await File('${directory.path}/$name.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      for (final scale in [1.0, 1.5]) {
        tester.view.physicalSize = scale == 1
            ? const Size(390, 844)
            : const Size(320, 740);
        for (final entry in {
          'light': AppTheme.lightTheme,
          'dark': AppTheme.darkTheme,
          'vibrant': AppTheme.vibrantTheme,
        }.entries) {
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: MembershipScope(
                runtime: runtime,
                child: MaterialApp(
                  key: ValueKey('${entry.key}-$scale'),
                  debugShowCheckedModeBanner: false,
                  theme: entry.value,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: const MembershipScreen(),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await capture('purchase-${entry.key}-$scale');
          expect(find.text('₺499,00'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text('Test satın alımını başlat'),
            160,
          );
          await tester.pumpAndSettle();
          final button = find.widgetWithText(
            FilledButton,
            'Test satın alımını başlat',
          );
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          final press = await tester.startGesture(tester.getCenter(button));
          await tester.pump(const Duration(milliseconds: 120));
          await capture('purchase-pressed-${entry.key}-$scale');
          await press.up();
          await tester.pumpAndSettle();
          expect(find.text('Yalnız Google Play lisans testi'), findsOneWidget);
          await tester.tap(find.text('Vazgeç'));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('Ücretsiz neler var?'),
            160,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Ücretsiz neler var?'));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.textContaining('Günlük Mozaik herkese ücretsiz.'),
            160,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Premium previews fit three themes, narrow screens and large text',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 740);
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
      final runtime = MembershipRuntime(
        gateway: const UnavailablePurchaseGateway(),
        demoLimitsEnabled: true,
      );
      final boundary = GlobalKey();
      for (final entry in {
        'light': AppTheme.lightTheme,
        'dark': AppTheme.darkTheme,
        'vibrant': AppTheme.vibrantTheme,
      }.entries) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: MembershipScope(
              runtime: runtime,
              child: MaterialApp(
                theme: entry.value,
                debugShowCheckedModeBanner: false,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.5)),
                  child: child!,
                ),
                home: AppShell(
                  key: ValueKey(entry.key),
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
        );
        await tester.pumpAndSettle();
        expect(find.text('Kaymakamlık Sınavı Atölyesi'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Konular').last);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Ekonomi'),
          180,
          scrollable: find.byType(Scrollable).first,
          maxScrolls: 50,
        );
        await tester.tap(find.text('Ekonomi'));
        await tester.pumpAndSettle();
        expect(find.byType(PremiumWelcomeDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final directory = Directory('build/design-review');
          await directory.create(recursive: true);
          await File('${directory.path}/premium-${entry.key}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
        await tester.scrollUntilVisible(
          find.text('Ücretsiz devam et'),
          100,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('Ücretsiz devam et'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Çalışma merkezim').last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      runtime.dispose();
      appearance.dispose();
    },
  );
}
