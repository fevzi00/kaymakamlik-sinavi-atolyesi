import 'package:core/core.dart';
import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

class MasteryCalculator {
  /// Simple mastery calculation: each correct answer adds 0.2, wrong subtracts 0.3. Min 0, Max 1.
  static UserItemState calculate(UserItemState currentState, LearningEvent event) {
    double newMastery = currentState.masteryScore;
    int newConsecutive = currentState.consecutiveCorrects;

    if (event.is_correct) {
      newMastery = (newMastery + 0.2).clamp(0.0, 1.0);
      newConsecutive++;
    } else {
      newMastery = (newMastery - 0.3).clamp(0.0, 1.0);
      newConsecutive = 0;
    }

    return currentState.copyWith(
      masteryScore: newMastery,
      consecutiveCorrects: newConsecutive,
      updatedAt: event.created_at,
    );
  }
}
