import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';

/// The Practice tab is the path. Without the tab, or a practice to count,
/// there is none, and Home keeps its counters.
const practicePathIsOn =
    Brand.featurePracticePath &&
    Brand.featurePractice &&
    (Brand.featureRefuge ||
        Brand.featureBodhicitta ||
        Brand.featureMandala ||
        Brand.featureVajrasattva ||
        Brand.featureGuruYoga);

/// Of the goal, in hundredths.
const _shares = [1, 10, 25, 50, 75, 100];

/// The numbers to reach on the way to [goal], which is the last. A very small
/// goal has fewer.
List<int> practicePathSteps(int goal) =>
    {
      for (final share in _shares)
        if ((goal * share / 100).round() case final step when step > 0) step,
    }.toList();

/// The furthest step reached today, or null.
int? practicePathStepReachedToday(PracticeCount count) {
  final before = count.total - count.today;
  return practicePathSteps(
    count.goal,
  ).where((step) => before < step && step <= count.total).lastOrNull;
}

/// How far one practice on the path has come.
class PracticePathLevel {
  PracticePathLevel(this.count, {required this.isOpen})
    : steps = practicePathSteps(
        count.isStarted ? count.goal : practiceDefaultGoal,
      );

  final PracticeCount count;

  /// Closed until the one before it is done, or people open it themselves.
  final bool isOpen;
  final List<int> steps;

  bool get isDone => count.isStarted && count.left == 0;

  bool isReached(int index) => count.isStarted && count.total >= steps[index];

  /// The step under way; null when it is closed, or done.
  int? get current {
    if (!isOpen || isDone) return null;
    final index = steps.indexWhere((step) => count.total < step);
    return index < 0 ? null : index;
  }

  /// How much of the way to the step under way is behind them, from 0 to 1.
  double get currentProgress {
    final index = current;
    if (index == null) return 0;
    final from = index == 0 ? 0 : steps[index - 1];
    return (count.total - from) / (steps[index] - from);
  }
}

/// The levels for [counts], in the order they are practised. The first is
/// open, and so is each one already begun or in [openedEarly], by its index.
List<PracticePathLevel> practicePathLevels(
  List<PracticeCount> counts, {
  Set<int> openedEarly = const {},
}) {
  final levels = <PracticePathLevel>[];
  for (final (index, count) in counts.indexed) {
    levels.add(
      PracticePathLevel(
        count,
        isOpen:
            index == 0 ||
            count.isStarted ||
            levels.last.isDone ||
            openedEarly.contains(index),
      ),
    );
  }
  return levels;
}
