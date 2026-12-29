import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/platform/platform_info.dart';
import 'package:flutter_pecha/core/services/audio/audio_handler.dart';
import 'package:flutter_pecha/core/services/service_providers.dart';
import 'package:flutter_pecha/core/utils/app_logger.dart';
import 'package:flutter_pecha/features/timer/presentation/services/timer_keep_alive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

final handsFreeBackgroundProvider = Provider.autoDispose<HandsFreeBackground>((
  ref,
) {
  final background = HandsFreeAudioBackground(
    PlatformInfo.isAndroid ? ref.watch(appAudioHandlerProvider) : null,
  );
  ref.onDispose(background.dispose);
  return background;
});

/// Lets the bells go on with the screen off, or in another app.
abstract class HandsFreeBackground {
  /// [title] is for the notification. [onStopped] is called when something
  /// else stops it: the notification's pause button, or a phone call.
  void start({required String title, required void Function() onStopped});
  void stop();
  void dispose();
}

/// Plays silence. On Android through the app's audio service, which shows a
/// notification and keeps the phone awake; on iOS as the timer does. Without
/// either, it just runs while the app is open.
class HandsFreeAudioBackground implements HandsFreeBackground {
  HandsFreeAudioBackground(this._handler);

  final AppAudioHandler? _handler;
  final _logger = AppLogger('HandsFreeBackground');
  final _iosKeepAlive = TimerAudioKeepAlive();
  StreamSubscription<bool>? _playing;
  bool _wanted = false;

  /// One after the other: a quick pause and resume must not overlap.
  Future<void> _operations = Future.value();

  @override
  void start({required String title, required void Function() onStopped}) {
    _wanted = true;
    unawaited(_iosKeepAlive.start());
    final handler = _handler;
    if (handler == null) return;
    _enqueue(() async {
      if (!_wanted) return;
      await handler.setAudioSource(
        url: AppAssets.silence,
        item: MediaItem(id: 'hands-free', title: title),
      );
      await handler.player.setLoopMode(LoopMode.one);
      if (!_wanted) return;
      // Only completes when it stops.
      unawaited(handler.play());
      await _playing?.cancel();
      _playing = handler.player.playingStream.skipWhile((on) => !on).listen((
        isPlaying,
      ) {
        if (!isPlaying && _wanted) onStopped();
      });
    });
  }

  @override
  void stop() {
    if (!_wanted) return;
    _wanted = false;
    unawaited(_iosKeepAlive.stop());
    final handler = _handler;
    if (handler == null) return;
    _enqueue(() async {
      if (_wanted) return;
      await _playing?.cancel();
      _playing = null;
      await handler.stop();
      await handler.player.setLoopMode(LoopMode.off);
    });
  }

  void _enqueue(Future<void> Function() operation) {
    _operations = _operations.then((_) => operation()).catchError((Object e) {
      _logger.warning('Could not hold or release the audio: $e');
    });
  }

  @override
  void dispose() {
    stop();
    unawaited(_iosKeepAlive.dispose());
  }
}
