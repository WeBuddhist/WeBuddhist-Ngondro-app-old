import 'dart:async';

import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kept on this phone, so they are chosen once.
final handsFreeSettingsProvider =
    StateNotifierProvider<HandsFreeSettingsNotifier, HandsFreeSettings>(
      (ref) => HandsFreeSettingsNotifier(SharedPreferencesService.instance),
    );

class HandsFreeSettingsNotifier extends StateNotifier<HandsFreeSettings> {
  HandsFreeSettingsNotifier(this._preferences)
    : super(
        HandsFreeSettings.decode(
          _preferences.getSync<String>(StorageKeys.handsFree),
        ),
      ) {
    unawaited(_load());
  }

  final SharedPreferencesService _preferences;
  bool _changed = false;

  /// For when the preferences weren't in memory yet.
  Future<void> _load() async {
    final stored = await _preferences.get<String>(StorageKeys.handsFree);
    if (mounted && !_changed) state = HandsFreeSettings.decode(stored);
  }

  void set(HandsFreeSettings settings) {
    _changed = true;
    state = settings;
    unawaited(_preferences.set(StorageKeys.handsFree, settings.encode()));
  }
}
