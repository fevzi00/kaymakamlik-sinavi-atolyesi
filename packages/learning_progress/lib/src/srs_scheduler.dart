import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';
import 'mastery_calculator.dart';

class SrsScheduler {
  /// Simple Leitner-like spacing:
  /// Consecutive Corrects:
  /// 1 -> +1 day
  /// 2 -> +3 days
  /// 3 -> +7 days
  /// 4 -> +14 days
  /// 5+ -> +30 days
  /// Wrong -> +0 days (review today/tomorrow)
  static final List<int> _intervals = [0, 1, 3, 7, 14, 30];

  static UserItemState scheduleNextReview(UserItemState state) {
    int intervalIndex = state.consecutiveCorrects.clamp(0, _intervals.length - 1);
    int daysToAdd = _intervals[intervalIndex];

    // if wrong, daysToAdd is 0, so review is effectively "now"
    final nextReview = DateTime.now().add(Duration(days: daysToAdd));

    return state.copyWith(nextReviewAt: Value(nextReview));
  }
}
