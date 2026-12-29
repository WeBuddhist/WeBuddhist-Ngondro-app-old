import 'dart:async';

import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the texts of the practices are in English, not in Tibetan. One
/// choice for all of them, kept on this phone.
final practiceInEnglishProvider =
    StateNotifierProvider<PracticeInEnglishNotifier, bool>(
      (ref) => PracticeInEnglishNotifier(SharedPreferencesService.instance),
    );

class PracticeInEnglishNotifier extends StateNotifier<bool> {
  PracticeInEnglishNotifier(this._preferences)
    : super(
        _preferences.getSync<bool>(StorageKeys.practiceInEnglish) ?? false,
      ) {
    unawaited(_load());
  }

  final SharedPreferencesService _preferences;
  bool _changed = false;

  /// For when the preferences weren't in memory yet.
  Future<void> _load() async {
    final stored = await _preferences.get<bool>(StorageKeys.practiceInEnglish);
    if (mounted && !_changed) state = stored ?? false;
  }

  void choose({required bool english}) {
    _changed = true;
    state = english;
    unawaited(_preferences.set(StorageKeys.practiceInEnglish, english));
  }
}
