import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';

/// The minutes people can choose for each thought.
const fourThoughtsMinutes = [1, 3, 5];

/// How far the four thoughts have come on [day], and the time chosen for them.
class FourThoughtsPractice extends Equatable {
  const FourThoughtsPractice({
    this.minutes = 1,
    this.day = '',
    this.done = 0,
    this.finished = false,
  });

  /// Falls back to a new practice for anything it can't read.
  factory FourThoughtsPractice.decode(String? stored) {
    if (stored == null) return const FourThoughtsPractice();
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      final minutes = json['minutes'] as int;
      return FourThoughtsPractice(
        minutes:
            fourThoughtsMinutes.contains(minutes)
                ? minutes
                : fourThoughtsMinutes.first,
        day: json['day'] as String,
        done: (json['done'] as int).clamp(0, fourThoughts.length),
        finished: json['finished'] as bool,
      );
    } catch (_) {
      return const FourThoughtsPractice();
    }
  }

  /// For each thought.
  final int minutes;

  /// The local day [done] and [finished] are for, as `2026-12-27`.
  final String day;

  /// Thoughts done in the round under way; 0 once it is dedicated.
  final int done;

  /// A whole round was dedicated on [day].
  final bool finished;

  static String dayOf(DateTime date) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).toIso8601String().substring(0, 10);

  /// As it stands at [now]: a new day starts afresh and keeps only the time.
  FourThoughtsPractice at(DateTime now) =>
      day == dayOf(now)
          ? this
          : FourThoughtsPractice(minutes: minutes, day: dayOf(now));

  FourThoughtsPractice copyWith({int? minutes, int? done, bool? finished}) =>
      FourThoughtsPractice(
        minutes: minutes ?? this.minutes,
        day: day,
        done: done ?? this.done,
        finished: finished ?? this.finished,
      );

  String encode() => jsonEncode({
    'minutes': minutes,
    'day': day,
    'done': done,
    'finished': finished,
  });

  @override
  List<Object?> get props => [minutes, day, done, finished];
}
