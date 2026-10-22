import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:question_engine/question_engine.dart';
import 'package:kaymakam_app/features/session/widgets/task_matching_widget.dart';
import 'package:kaymakam_app/features/session/widgets/task_fill_blank_widget.dart';
import 'package:kaymakam_app/features/session/widgets/task_flashcard_widget.dart';

Widget host(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets(
    'matching requires every choice and submits the selected mapping',
    (tester) async {
      Map<String, String>? answer;
      await tester.pumpWidget(
        host(
          TaskMatchingWidget(
            task: const TaskMatching(
              prompt: 'Eşleştir',
              pairs: {'A': 'Bir', 'B': 'İki'},
            ),
            onAnswer: (value) => answer = value,
          ),
        ),
      );
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bir').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İki').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eşleştirmeleri kontrol et'));
      await tester.pump();
      expect(answer, {'A': 'Bir', 'B': 'İki'});
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
    },
  );

  testWidgets('blank is choice-only and submits once', (tester) async {
    final answers = <String>[];
    await tester.pumpWidget(
      host(
        TaskFillBlankWidget(
          task: const TaskFillBlank(text: 'Başkent ___', blank_word: 'Ankara'),
          options: const ['İzmir', 'Ankara', 'Bursa'],
          onAnswer: answers.add,
        ),
      ),
    );
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Ankara'));
    await tester.pump();
    await tester.tap(find.text('İzmir'));
    expect(answers, ['Ankara']);
    expect(find.text('Doğru cevap'), findsOneWidget);
  });

  testWidgets(
    'flashcard reveals before rating and sends evaluator-compatible integer',
    (tester) async {
      final ratings = <int>[];
      const task = TaskFlashcard(front: 'Soru', back: 'Cevap');
      await tester.pumpWidget(
        host(TaskFlashcardWidget(task: task, onAnswer: ratings.add)),
      );
      expect(find.text('Kolaydı'), findsNothing);
      await tester.tap(find.text('Cevabı Göster'));
      await tester.pump();
      expect(find.text('Cevap'), findsOneWidget);
      await tester.tap(find.text('Kolaydı'));
      await tester.pump();
      expect(ratings, [3]);
      expect(FlashcardEvaluator().evaluate(task, ratings.single), 1);
      await tester.tap(find.text('Kolaydı'));
      expect(ratings, [3]);
    },
  );
}
