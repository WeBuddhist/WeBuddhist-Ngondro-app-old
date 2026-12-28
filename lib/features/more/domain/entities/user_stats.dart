import 'package:equatable/equatable.dart';

class StreakStats extends Equatable {
  final int current;
  final int highest;
  final List<int> week;

  const StreakStats({
    required this.current,
    required this.highest,
    required this.week,
  });

  @override
  List<Object?> get props => [current, highest, week];
}

class UserStats extends Equatable {
  final StreakStats streak;
  final int totalTimer;
  final int totalAccumulated;
  final int totalPracticeDays;

  /// Every day the streak has counted, in a row or not.
  final int activeDays;

  const UserStats({
    required this.streak,
    required this.totalTimer,
    required this.totalAccumulated,
    required this.totalPracticeDays,
    this.activeDays = 0,
  });

  static const empty = UserStats(
    streak: StreakStats(current: 0, highest: 0, week: []),
    totalTimer: 0,
    totalAccumulated: 0,
    totalPracticeDays: 0,
  );

  @override
  List<Object?> get props => [
    streak,
    totalTimer,
    totalAccumulated,
    totalPracticeDays,
    activeDays,
  ];
}
