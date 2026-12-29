import 'dart:convert';

import 'package:equatable/equatable.dart';

/// How rounds count by themselves: the time for each part of one, and when to
/// stop.
class HandsFreeSettings extends Equatable {
  const HandsFreeSettings({this.recite = 20, this.act = 10, this.target = 108});

  /// Falls back to [usual] for anything it can't read.
  factory HandsFreeSettings.decode(
    String? stored, {
    HandsFreeSettings usual = const HandsFreeSettings(),
  }) {
    if (stored == null) return usual;
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      final target = json['target'] as int;
      return HandsFreeSettings(
        recite: _within(json['recite'] as int),
        act: _within(json['act'] as int),
        target: targets.contains(target) ? target : usual.target,
      );
    } catch (_) {
      return usual;
    }
  }

  static const minSeconds = 5;
  static const maxSeconds = 120;
  static const step = 5;

  /// 0 goes on until it is stopped.
  static const targets = [21, 108, 0];

  /// Seconds for what is recited.
  final int recite;

  /// Seconds for what is done after it: a prostration, or clearing the plate.
  final int act;
  final int target;

  /// Seconds for one round.
  int get round => recite + act;

  int get minutes => (round * target / 60).ceil();

  static int _within(int seconds) => seconds.clamp(minSeconds, maxSeconds);

  HandsFreeSettings copyWith({int? recite, int? act, int? target}) =>
      HandsFreeSettings(
        recite: _within(recite ?? this.recite),
        act: _within(act ?? this.act),
        target: target ?? this.target,
      );

  String encode() =>
      jsonEncode({'recite': recite, 'act': act, 'target': target});

  @override
  List<Object?> get props => [recite, act, target];
}
