import 'dart:async';

import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_count.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kept on this phone only, for guests too, and the same for every account on
/// it. Null until it is read. Read it through [RefugeCount.at]: what is stored
/// may be yesterday's.
final refugeCountProvider =
    StateNotifierProvider<RefugeCountNotifier, RefugeCount?>(
      (ref) => RefugeCountNotifier(
        SharedPreferencesService.instance,
        ref.watch(fourThoughtsClockProvider),
      ),
    );

class RefugeCountNotifier extends StateNotifier<RefugeCount?> {
  RefugeCountNotifier(this._preferences, this._now) : super(null) {
    final stored = _preferences.getSync<String>(StorageKeys.refugeCount);
    if (stored != null) {
      state = RefugeCount.decode(stored);
    } else {
      unawaited(_load());
    }
  }

  final SharedPreferencesService _preferences;
  final DateTime Function() _now;

  Future<void> _load() async {
    final stored = await _preferences.get<String>(StorageKeys.refugeCount);
    if (mounted && state == null) state = RefugeCount.decode(stored);
  }

  void start({required int soFar, required int goal}) => _save(
    RefugeCount(
      goal: goal > 0 ? goal : refugeDefaultGoal,
      total: soFar,
    ).at(_now()),
  );

  /// Returns the count with [rounds] in it, or null when there is none to add
  /// to.
  RefugeCount? add(int rounds) => _change((count) => count.add(rounds));

  void undo() => _change((count) => count.undo());

  /// Only while nothing has been counted since [count].
  void undoIfStill(RefugeCount? count) {
    if (state == count) undo();
  }

  /// Nothing before the stored count is read, so that it is never written over.
  RefugeCount? _change(RefugeCount Function(RefugeCount) change) {
    final count = state;
    if (count == null || !count.isStarted) return null;
    return _save(change(count.at(_now())));
  }

  RefugeCount _save(RefugeCount count) {
    state = count;
    unawaited(_preferences.set(StorageKeys.refugeCount, count.encode()));
    return count;
  }
}
