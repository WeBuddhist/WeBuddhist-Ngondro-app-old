import 'dart:async';

import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef HandsFreeSettingsProvider =
    StateNotifierProvider<HandsFreeSettingsNotifier, HandsFreeSettings>;

/// Kept on this phone under [storageKey], so they are chosen once for each
/// practice. [usual] until then.
HandsFreeSettingsProvider handsFreeSettingsProvider(
  String storageKey, {
  HandsFreeSettings usual = const HandsFreeSettings(),
}) => HandsFreeSettingsProvider(
  (ref) => HandsFreeSettingsNotifier(
    SharedPreferencesService.instance,
    storageKey: storageKey,
    usual: usual,
  ),
);

class HandsFreeSettingsNotifier extends StateNotifier<HandsFreeSettings> {
  HandsFreeSettingsNotifier(
    this._preferences, {
    required this.storageKey,
    required this.usual,
  }) : super(
         HandsFreeSettings.decode(
           _preferences.getSync<String>(storageKey),
           usual: usual,
         ),
       ) {
    unawaited(_load());
  }

  final SharedPreferencesService _preferences;
  final String storageKey;
  final HandsFreeSettings usual;
  bool _changed = false;

  /// For when the preferences weren't in memory yet.
  Future<void> _load() async {
    final stored = await _preferences.get<String>(storageKey);
    if (mounted && !_changed) {
      state = HandsFreeSettings.decode(stored, usual: usual);
    }
  }

  void set(HandsFreeSettings settings) {
    _changed = true;
    state = settings;
    unawaited(_preferences.set(storageKey, settings.encode()));
  }
}
