import 'dart:async';

import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef KeptChoiceProvider<T extends Object> =
    StateNotifierProvider<KeptChoiceNotifier<T>, T>;

/// A small choice kept on this phone under [storageKey]. [usual] until one is
/// made.
KeptChoiceProvider<T> keptChoiceProvider<T extends Object>(
  String storageKey, {
  required T usual,
}) => KeptChoiceProvider<T>(
  (ref) => KeptChoiceNotifier<T>(
    SharedPreferencesService.instance,
    storageKey: storageKey,
    usual: usual,
  ),
);

class KeptChoiceNotifier<T extends Object> extends StateNotifier<T> {
  KeptChoiceNotifier(
    this._preferences, {
    required this.storageKey,
    required T usual,
  }) : super(_preferences.getSync<T>(storageKey) ?? usual) {
    unawaited(_load());
  }

  final SharedPreferencesService _preferences;
  final String storageKey;
  bool _changed = false;

  /// For when the preferences weren't in memory yet.
  Future<void> _load() async {
    final stored = await _preferences.get<T>(storageKey);
    if (mounted && !_changed && stored != null) state = stored;
  }

  void choose(T choice) {
    _changed = true;
    state = choice;
    unawaited(_preferences.set(storageKey, choice));
  }
}
