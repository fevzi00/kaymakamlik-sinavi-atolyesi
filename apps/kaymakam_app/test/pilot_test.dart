import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaymakam_app/features/pilot/pilot_content.dart';
import 'package:kaymakam_app/features/pilot/pilot_screen.dart';
import 'package:kaymakam_app/features/pilot/pilot_review_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Recovery exports exact bytes and clearing leaves unrelated settings alone', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PilotReviewStore.storageKey, '{broken');
    await prefs.setString('unrelated-setting', 'keep');
    final store = PilotReviewStore();
    expect(await store.recoveryData(), '{broken');
    await store.clear();
    expect(await store.recoveryData(), isNull);
    expect(prefs.getString('unrelated-setting'), 'keep');
  });
  test('Review notes and position survive a fresh store instance', () async {
    final questions = parsePilot(await rootBundle.loadString(pilotAssetPath));
    final review = PilotReview()..note = 'Maddeyi tekrar kontrol et';
    review.issues.add('Belirsiz');
    await PilotReviewStore().save(questions, 12, {questions.first.id: review});
    final saved = await PilotReviewStore().load(questions);
    expect(saved.index, 12);
    expect(saved.reviews[questions.first.id]!.note, review.note);
    expect(saved.reviews[questions.first.id]!.issues, {'Belirsiz'});
  });
  test(
    'Fast saves snapshot their input and preserve the latest edit',
    () async {
      final questions = parsePilot(await rootBundle.loadString(pilotAssetPath));
      final store = PilotReviewStore();
      final review = PilotReview()..note = 'Önceki';
      final first = store.save(questions, 0, {questions.first.id: review});
      review.note = 'Son';
      final last = store.save(questions, 2, {questions.first.id: review});
      await Future.wait([first, last]);
      final saved = await PilotReviewStore().load(questions);
      expect(saved.index, 2);
      expect(saved.reviews[questions.first.id]!.note, 'Son');
    },
  );
  test('Corrupt and incompatible records are not silently replaced', () async {
    final questions = parsePilot(await rootBundle.loadString(pilotAssetPath));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PilotReviewStore.storageKey, '{broken');
    await expectLater(
      PilotReviewStore().load(questions),
      throwsFormatException,
    );
    expect(prefs.getString(PilotReviewStore.storageKey), '{broken');
    await PilotReviewStore().save(questions, 0, {});
    final raw = prefs.getString(PilotReviewStore.storageKey)!;
    await expectLater(
      PilotReviewStore().load(questions.reversed.toList()),
      throwsFormatException,
    );
    expect(prefs.getString(PilotReviewStore.storageKey), raw);
  });
  test('Bundled admin pilot loads all 25 questions as runtime tasks', () async {
    final raw = await rootBundle.loadString(pilotAssetPath);
    final questions = parsePilot(raw);
    expect(questions.length, 25);
    expect(questions.map((q) => q.id).toSet().length, 25);
    for (final q in questions) {
      expect(q.task, isNotNull);
    }
    expect(questions.where((q) => q.kind == 'single_choice').length, 10);
  });
  test(
    'Report includes only annotated questions and keeps source attribution',
    () async {
      final questions = parsePilot(await rootBundle.loadString(pilotAssetPath));
      final review = PilotReview()..note = 'Kontrol edilmeli';
      review.issues.add('Belirsiz');
      final report = jsonDecode(
        pilotReport(questions, {
          questions.first.id: review,
          questions.last.id: PilotReview(),
        }),
      );
      expect(report['reviews'], hasLength(1));
      expect(report['reviews'][0]['article'], 1);
      expect(report['reviews'][0]['note'], 'Kontrol edilmeli');
      expect(report['format'], 'pilot-review-v1');
    },
  );
  test('Malformed answers fail before the test session opens', () {
    expect(
      () => parsePilot(
        jsonEncode({
          'questions': [
            {
              'kind': 'single_choice',
              'prompt': 'Test',
              'answer': 'Missing',
              'explanation': 'Test',
              'article': 1,
              'options': ['A', 'B'],
            },
          ],
        }),
      ),
      throwsFormatException,
    );
  });
  testWidgets(
    'Pilot opens without database and renders existing exercise widget',
    (tester) async {
      await tester.runAsync(() async {
        // Load the real asset outside the fake widget-test clock.
        await rootBundle.loadString(pilotAssetPath);
        await tester.pumpWidget(const MaterialApp(home: PilotScreen()));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(find.text('İçerik test alanı'), findsOneWidget);
      expect(find.text('Soru 1 / 25 · Madde 1'), findsOneWidget);
      expect(find.text('Cumhuriyet'), findsOneWidget);
      await tester.tap(find.text('Cumhuriyet'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Beklenen yanıt: Cumhuriyet'),
        250,
      );
      expect(find.text('Beklenen yanıt: Cumhuriyet'), findsOneWidget);
    },
  );
}
