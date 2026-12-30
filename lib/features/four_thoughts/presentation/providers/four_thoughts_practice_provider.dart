import 'dart:async';

import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/storage/preferences_service.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/auth/presentation/providers/state_providers.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts_practice.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_recording.dart';
import 'package:flutter_pecha/features/home/presentation/providers/use_case_providers.dart';
import 'package:flutter_pecha/features/more/domain/entities/user_stats.dart';
import 'package:flutter_pecha/features/more/presentation/providers/use_case_providers.dart';
import 'package:flutter_pecha/features/timer/presentation/services/timer_sound_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fourThoughtsClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Kept on this phone, for guests too. Read it through
/// [FourThoughtsPractice.at]: what is stored may be yesterday's.
final fourThoughtsPracticeProvider =
    StateNotifierProvider<FourThoughtsPracticeNotifier, FourThoughtsPractice>(
      (ref) => FourThoughtsPracticeNotifier(
        SharedPreferencesService.instance,
        ref.watch(fourThoughtsClockProvider),
      ),
    );

class FourThoughtsPracticeNotifier extends StateNotifier<FourThoughtsPractice> {
  FourThoughtsPracticeNotifier(this._preferences, this._now)
    : super(
        FourThoughtsPractice.decode(
          _preferences.getSync<String>(StorageKeys.fourThoughtsPractice),
        ),
      ) {
    unawaited(_load());
  }

  final SharedPreferencesService _preferences;
  final DateTime Function() _now;
  bool _changed = false;

  /// For when the preferences weren't in memory yet.
  Future<void> _load() async {
    final stored = await _preferences.get<String>(
      StorageKeys.fourThoughtsPractice,
    );
    if (mounted && !_changed) state = FourThoughtsPractice.decode(stored);
  }

  /// [count] thoughts of this round are done.
  void setDone(int count) => _save(state.at(_now()).copyWith(done: count));

  /// The round was dedicated.
  void finish() => _save(state.at(_now()).copyWith(done: 0, finished: true));

  void _save(FourThoughtsPractice practice) {
    _changed = true;
    state = practice;
    unawaited(
      _preferences.set(StorageKeys.fourThoughtsPractice, practice.encode()),
    );
  }
}

/// The brand's recordings, one for each thought.
final fourThoughtsAudioProvider = Provider<List<String>>(
  (ref) => Brand.fourThoughtsAudio,
);

final fourThoughtsRecordingProvider =
    Provider.autoDispose<FourThoughtsRecording>((ref) {
      final recording = FourThoughtsRecordingPlayer();
      ref.onDispose(recording.dispose);
      return recording;
    });

/// Rings when a thought's recording has ended.
final fourThoughtsBellProvider = Provider.autoDispose<TimerBellPlayer>((ref) {
  final bell = TimerSoundPlayer();
  ref.onDispose(bell.dispose);
  return bell;
});

/// The streak, read again when the practice ends: the backend counts the day
/// as it answers. Null for guests, and when it can't be read.
final fourThoughtsStreakProvider = FutureProvider.autoDispose<UserStats?>((
  ref,
) async {
  final hasAccount = ref.watch(
    authProvider.select((auth) => auth.isLoggedIn && !auth.isGuest),
  );
  if (!hasAccount) return null;
  final stats = ref.read(userStatsRepositoryProvider);
  // First, so that the number on Home follows too.
  await ref.read(streakDomainRepositoryProvider).refreshStreak();
  return (await stats.refreshUserStats()).fold((_) => null, (stats) => stats);
});
