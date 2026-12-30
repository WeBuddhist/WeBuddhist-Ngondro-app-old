import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_pecha/core/utils/app_logger.dart';
import 'package:just_audio/just_audio.dart';

enum RecordingStatus { stopped, playing, ended }

/// Plays the recording for a thought, once.
abstract class FourThoughtsRecording {
  ValueListenable<RecordingStatus> get status;

  /// How far it has come, from 0 to 1.
  ValueListenable<double> get progress;

  /// Plays [asset] from its beginning, in place of another.
  void start(String asset);

  void pause();

  /// Goes on where it stopped. After a failure it tries again.
  void resume();

  Future<void> dispose();
}

class FourThoughtsRecordingPlayer implements FourThoughtsRecording {
  final _logger = AppLogger('FourThoughtsRecording');

  @override
  final ValueNotifier<RecordingStatus> status = ValueNotifier(
    RecordingStatus.stopped,
  );

  @override
  final ValueNotifier<double> progress = ValueNotifier(0);

  String? _asset;

  /// A new one for each recording, so that nothing late from the last one can
  /// be taken for this one's. Null when it couldn't be loaded.
  AudioPlayer? _player;
  bool _loaded = false;
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void start(String asset) {
    _asset = asset;
    progress.value = 0;
    status.value = RecordingStatus.playing;
    unawaited(_open(asset));
  }

  @override
  void pause() {
    if (status.value != RecordingStatus.playing) return;
    status.value = RecordingStatus.stopped;
    if (_loaded) unawaited(_player?.pause());
  }

  @override
  void resume() {
    final asset = _asset;
    if (status.value != RecordingStatus.stopped || asset == null) return;
    status.value = RecordingStatus.playing;
    if (_loaded) {
      _play();
    } else if (_player == null) {
      unawaited(_open(asset));
    }
    // Still loading, it starts by itself.
  }

  Future<void> _open(String asset) async {
    _close();
    final player = _player = AudioPlayer();
    try {
      await player.setAsset(asset);
      if (_player != player) return;
      _loaded = true;
      _subscriptions
        ..add(player.positionStream.listen(_onPosition))
        ..add(
          player.processingStateStream
              .where((state) => state == ProcessingState.completed)
              .listen((_) => _onEnded()),
        )
        // The first value is only where it stands now.
        ..add(player.playingStream.skip(1).listen(_onPlaying));
      if (status.value == RecordingStatus.playing) _play();
    } catch (e) {
      if (_player == player) _onError(e);
    }
  }

  void _play() {
    final player = _player!;
    // Not awaited: it completes only when the recording stops.
    unawaited(
      player.play().catchError((Object e) {
        if (_player == player) _onError(e);
      }),
    );
  }

  void _onPosition(Duration position) {
    final length = _player?.duration?.inMilliseconds ?? 0;
    if (length == 0 || status.value == RecordingStatus.ended) return;
    progress.value = (position.inMilliseconds / length).clamp(0, 1).toDouble();
  }

  /// Something else stopped it, or let it go on: a call, another app, or
  /// headphones pulled out.
  void _onPlaying(bool playing) {
    if (status.value == RecordingStatus.ended) return;
    status.value = playing ? RecordingStatus.playing : RecordingStatus.stopped;
  }

  void _onEnded() {
    progress.value = 1;
    status.value = RecordingStatus.ended;
    // The phone's audio is free again.
    _close();
  }

  void _onError(Object error) {
    _logger.warning('Failed to play the recording: $error');
    // So that the next try loads it again.
    _close();
    if (status.value == RecordingStatus.playing) {
      status.value = RecordingStatus.stopped;
    }
  }

  void _close() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    unawaited(_player?.dispose());
    _player = null;
    _loaded = false;
  }

  @override
  Future<void> dispose() async {
    _close();
    status.dispose();
    progress.dispose();
  }
}
