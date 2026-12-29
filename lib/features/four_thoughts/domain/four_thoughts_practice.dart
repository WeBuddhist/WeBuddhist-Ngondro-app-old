import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';

/// How far the four thoughts have come on [day].
class FourThoughtsPractice extends Equatable {
  const FourThoughtsPractice({
    this.day = '',
    this.done = 0,
    this.finished = false,
  });

  /// Falls back to a new practice for anything it can't read.
  factory FourThoughtsPractice.decode(String? stored) {
    if (stored == null) return const FourThoughtsPractice();
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      return FourThoughtsPractice(
        day: json['day'] as String,
        done: (json['done'] as int).clamp(0, fourThoughts.length),
        finished: json['finished'] as bool,
      );
    } catch (_) {
      return const FourThoughtsPractice();
    }
  }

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

  /// As it stands at [now]: a new day starts afresh.
  FourThoughtsPractice at(DateTime now) =>
      day == dayOf(now) ? this : FourThoughtsPractice(day: dayOf(now));

  FourThoughtsPractice copyWith({int? done, bool? finished}) =>
      FourThoughtsPractice(
        day: day,
        done: done ?? this.done,
        finished: finished ?? this.finished,
      );

  String encode() =>
      jsonEncode({'day': day, 'done': done, 'finished': finished});

  @override
  List<Object?> get props => [day, done, finished];
}
