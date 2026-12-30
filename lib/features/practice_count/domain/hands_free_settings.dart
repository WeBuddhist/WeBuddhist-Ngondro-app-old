import 'dart:convert';

import 'package:equatable/equatable.dart';

/// The times and the ends people can choose from.
enum HandsFreeLimits {
  rounds(minSeconds: 5, maxSeconds: 120, step: 5, targets: [21, 108, 0]),

  /// For a short mantra: to the second, and whole malas.
  mantras(minSeconds: 2, maxSeconds: 15, step: 1, targets: [108, 324, 0]);

  const HandsFreeLimits({
    required this.minSeconds,
    required this.maxSeconds,
    required this.step,
    required this.targets,
  });

  final int minSeconds;
  final int maxSeconds;
  final int step;

  /// 0 goes on until it is stopped.
  final List<int> targets;

  int _within(int seconds) => seconds.clamp(minSeconds, maxSeconds);
}

/// How rounds count by themselves: the time for each part of one, and when to
/// stop.
class HandsFreeSettings extends Equatable {
  const HandsFreeSettings({
    this.recite = 20,
    this.act = 10,
    this.target = 108,
    this.limits = HandsFreeLimits.rounds,
  });

  /// One mantra after another, with nothing to do in between.
  const HandsFreeSettings.mantras({int pace = 3, int target = 108})
    : this(
        recite: pace,
        act: 0,
        target: target,
        limits: HandsFreeLimits.mantras,
      );

  /// Falls back to [usual] for anything it can't read.
  factory HandsFreeSettings.decode(
    String? stored, {
    HandsFreeSettings usual = const HandsFreeSettings(),
  }) {
    if (stored == null) return usual;
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      final target = json['target'] as int;
      return usual.copyWith(
        recite: json['recite'] as int,
        act: json['act'] as int,
        target: usual.limits.targets.contains(target) ? target : null,
      );
    } catch (_) {
      return usual;
    }
  }

  /// Seconds for what is recited.
  final int recite;

  /// Seconds for what is done after it: a prostration, or clearing the plate.
  /// 0 when nothing is.
  final int act;
  final int target;

  /// The practice's own, so not stored.
  final HandsFreeLimits limits;

  bool get countsMantras => limits == HandsFreeLimits.mantras;

  /// Seconds for one round.
  int get round => recite + act;

  int get minutes => (round * target / 60).ceil();

  HandsFreeSettings copyWith({int? recite, int? act, int? target}) =>
      HandsFreeSettings(
        recite: limits._within(recite ?? this.recite),
        act: countsMantras ? 0 : limits._within(act ?? this.act),
        target: target ?? this.target,
        limits: limits,
      );

  String encode() =>
      jsonEncode({'recite': recite, 'act': act, 'target': target});

  @override
  List<Object?> get props => [recite, act, target, limits];
}
