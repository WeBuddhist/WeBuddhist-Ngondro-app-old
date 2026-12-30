import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_pecha/core/utils/app_logger.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/kept_choice_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// A recording of what is recited once, to recite along with.
abstract class PracticeVoice {
  /// At its own speed. Null until it is loaded, or when it can't be.
  ValueListenable<Duration?> get length;

  void setSpeed(double speed);

  /// Again and again, until it is paused.
  void repeat();

  /// Once, from [from] on: 0 is its beginning, 1 its end.
  void playOnce({double from = 0});

  void pause();

  Future<void> dispose();
}

/// A practice's voice, and what people chose for it on this phone.
class PracticeVoiceSettings {
  const PracticeVoiceSettings({
    required this.voice,
    required this.isOn,
    required this.speed,
  });

  static const speeds = [0.75, 1.0, 1.25, 1.5];

  /// Null without a recording.
  final ProviderListenable<PracticeVoice?> voice;
  final KeptChoiceProvider<bool> isOn;

  /// One of [speeds].
  final KeptChoiceProvider<double> speed;
}

class PracticeVoicePlayer implements PracticeVoice {
  PracticeVoicePlayer(this._asset) {
    unawaited(_load());
  }

  final String _asset;
  final _logger = AppLogger('PracticeVoice');
  final _player = AudioPlayer();
  bool _disposed = false;
  bool _playing = false;
  bool _repeats = false;

  @override
  final ValueNotifier<Duration?> length = ValueNotifier(null);

  Future<void> _load() async {
    try {
      final loaded = await _player.setAsset(_asset);
      if (_disposed) return;
      length.value = loaded;
      // Asked for while it was loading.
      if (_playing && _repeats) repeat();
    } catch (e) {
      if (!_disposed) _logger.warning('Failed to load the voice: $e');
    }
  }

  @override
  void setSpeed(double speed) => _run(() => _player.setSpeed(speed));

  @override
  void repeat() => _start(repeats: true);

  @override
  void playOnce({double from = 0}) => _start(repeats: false, from: from);

  void _start({required bool repeats, double from = 0}) {
    _playing = true;
    _repeats = repeats;
    final length = this.length.value;
    if (length == null) return;
    _run(() async {
      await _player.setLoopMode(repeats ? LoopMode.one : LoopMode.off);
      await _player.seek(length * from);
      // Paused meanwhile. Completes only when it stops.
      if (_playing && !_disposed) await _player.play();
    });
  }

  @override
  void pause() {
    if (!_playing) return;
    _playing = false;
    _run(_player.pause);
  }

  void _run(Future<void> Function() action) => unawaited(
    action().catchError((Object e) {
      if (!_disposed) _logger.warning('The voice failed: $e');
    }),
  );

  @override
  Future<void> dispose() async {
    _disposed = true;
    _playing = false;
    length.dispose();
    await _player.dispose();
  }
}
