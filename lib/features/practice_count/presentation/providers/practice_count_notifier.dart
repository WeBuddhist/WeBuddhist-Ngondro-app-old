import 'dart:async';

import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef PracticeCountProvider =
    StateNotifierProvider<PracticeCountNotifier, PracticeCount?>;

/// The count kept under [storageKey], on this phone only, for guests too, and
/// the same for every account on it. Null until it is read. Read it through
/// [PracticeCount.at]: what is stored may be yesterday's.
PracticeCountProvider practiceCountProvider(String storageKey) =>
    PracticeCountProvider(
      (ref) => PracticeCountNotifier(
        SharedPreferencesService.instance,
        ref.watch(fourThoughtsClockProvider),
        storageKey: storageKey,
      ),
    );

class PracticeCountNotifier extends StateNotifier<PracticeCount?> {
  PracticeCountNotifier(
    this._preferences,
    this._now, {
    required this.storageKey,
  }) : super(null) {
    final stored = _preferences.getSync<String>(storageKey);
    if (stored != null) {
      state = PracticeCount.decode(stored);
    } else {
      unawaited(_load());
    }
  }

  final SharedPreferencesService _preferences;
  final DateTime Function() _now;
  final String storageKey;

  Future<void> _load() async {
    final stored = await _preferences.get<String>(storageKey);
    if (mounted && state == null) state = PracticeCount.decode(stored);
  }

  void start({required int soFar, required int goal}) => _save(
    PracticeCount(
      goal: goal > 0 ? goal : practiceDefaultGoal,
      total: soFar,
    ).at(_now()),
  );

  /// Returns the count with [rounds] in it, or null when there is none to add
  /// to.
  PracticeCount? add(int rounds) => _change((count) => count.add(rounds));

  void correct({required int today, required int total, required int goal}) =>
      _change(
        (count) => count.corrected(today: today, total: total, goal: goal),
      );

  void undo() => _change((count) => count.undo());

  /// Only while nothing has been counted since [count].
  void undoIfStill(PracticeCount? count) {
    if (state == count) undo();
  }

  /// Nothing before the stored count is read, so that it is never written over.
  PracticeCount? _change(PracticeCount Function(PracticeCount) change) {
    final count = state;
    if (count == null || !count.isStarted) return null;
    return _save(change(count.at(_now())));
  }

  PracticeCount _save(PracticeCount count) {
    state = count;
    unawaited(_preferences.set(storageKey, count.encode()));
    return count;
  }
}
