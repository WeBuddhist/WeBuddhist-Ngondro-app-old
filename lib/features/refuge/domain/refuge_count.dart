import 'dart:convert';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts_practice.dart';

/// PLACEHOLDER TEXT, like the four thoughts': a practitioner has to approve or
/// replace it before release. Not in the ARB files, so nobody translates it.
const refugePrayer = [
  'ནམ་མཁའི་གནས་སུ་ནམ་མཁའ་གང་བ་ཡི། །',
  'བླ་མ་ཡིད་དམ་མཁའ་འགྲོའི་ཚོགས་རྣམས་དང་། །',
  'སངས་རྒྱས་ཆོས་དང་འཕགས་པའི་དགེ་འདུན་ལ། །',
  'བདག་དང་འགྲོ་དྲུག་གུས་པས་སྐྱབས་སུ་མཆི། །',
];

const refugePrayerMeaning =
    'With all beings, I respectfully take refuge in the gurus, yidams and '
    'dakinis who fill the sky, and in the Buddha, Dharma and noble Sangha.';

/// The usual number of rounds, unless a teacher gives another.
const refugeDefaultGoal = 100000;

/// Digits people can type, and so the most one number can hold.
const refugeMaxDigits = 7;

/// Rounds of the refuge prayer, each said with one prostration.
class RefugeCount extends Equatable {
  const RefugeCount({
    this.goal = 0,
    this.total = 0,
    this.day = '',
    this.today = 0,
    this.additions = const [],
  });

  /// Falls back to a count not started for anything it can't read.
  factory RefugeCount.decode(String? stored) {
    if (stored == null) return const RefugeCount();
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      return RefugeCount(
        goal: json['goal'] as int,
        total: json['total'] as int,
        day: json['day'] as String,
        today: json['today'] as int,
        additions: (json['additions'] as List).cast<int>().toList(),
      );
    } catch (_) {
      return const RefugeCount();
    }
  }

  static const mala = 108;

  /// How many additions can be taken back.
  static const _undoLimit = 50;

  /// 0 until the practice is started.
  final int goal;

  /// Every round so far, with those from before the app.
  final int total;

  /// The local day [today] and [additions] are for, as `2026-12-28`.
  final String day;
  final int today;

  /// The latest ones of [day], to take back: 1 for a tap, more by hand.
  final List<int> additions;

  bool get isStarted => goal > 0;
  int get left => max(0, goal - total);
  double get progress => isStarted ? min(1, total / goal) : 0;
  int get malas => today ~/ mala;

  /// The last round of a mala was just counted.
  bool get isMalaFull => today > 0 && today % mala == 0;

  /// How much of the mala under way is done, from 0 to 1.
  double get malaProgress => isMalaFull ? 1 : today % mala / mala;

  /// As it stands at [now]: a new day starts at 0 and keeps the total.
  RefugeCount at(DateTime now) {
    final day = FourThoughtsPractice.dayOf(now);
    return day == this.day
        ? this
        : RefugeCount(goal: goal, total: total, day: day);
  }

  RefugeCount add(int rounds) => RefugeCount(
    goal: goal,
    total: total + rounds,
    day: day,
    today: today + rounds,
    additions: [
      ...additions.skip(max(0, additions.length + 1 - _undoLimit)),
      rounds,
    ],
  );

  /// Without the latest addition of the day.
  RefugeCount undo() =>
      additions.isEmpty
          ? this
          : RefugeCount(
            goal: goal,
            total: total - additions.last,
            day: day,
            today: today - additions.last,
            additions: additions.sublist(0, additions.length - 1),
          );

  String encode() => jsonEncode({
    'goal': goal,
    'total': total,
    'day': day,
    'today': today,
    'additions': additions,
  });

  @override
  List<Object?> get props => [goal, total, day, today, additions];
}
