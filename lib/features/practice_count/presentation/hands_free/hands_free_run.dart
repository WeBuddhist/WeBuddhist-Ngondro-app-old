import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

enum HandsFreeStage { ready, running, paused, done }

/// Rounds that count by themselves. First some seconds to get into place; then
/// every round starts with a bell for reciting, and a click for what follows.
/// It counts when its time is over; one left in the middle doesn't. Three bells
/// after the last. Without anything to do after reciting, rounds follow each
/// other.
class HandsFreeRun extends ChangeNotifier {
  HandsFreeRun({
    required this.recite,
    required this.act,
    required this.target,
    this.bellEvery = 1,
    required this.onBell,
    required this.onClick,
    this.onBegin,
    required this.onRound,
  });

  static const readySeconds = 10;
  static const _step = Duration(milliseconds: 50);

  /// The most one step can add. While the phone holds the app back no bell
  /// sounds, so that time isn't practice either.
  static const _mostSteps = 40;
  static const _betweenLastBells = Duration(seconds: 3);

  /// The time for each part of a round.
  Duration recite;
  Duration act;

  /// 0 goes on until it is stopped.
  final int target;

  /// How many rounds from one bell to the next. The others start with a click.
  final int bellEvery;
  final VoidCallback onBell;

  /// Reciting is over, or a round starts without a bell.
  final VoidCallback onClick;

  /// Every round starts, also with a bell.
  final VoidCallback? onBegin;
  final VoidCallback onRound;

  HandsFreeStage get stage => _stage;
  HandsFreeStage _stage = HandsFreeStage.ready;

  /// In the first part of a round, not in the second.
  bool get isReciting => _isReciting;
  bool _isReciting = true;

  /// How much of a round is for reciting. Getting ready has one part only.
  double get split => switch (_stage) {
    HandsFreeStage.ready || HandsFreeStage.done => 1,
    _ => recite.inMilliseconds / (recite + act).inMilliseconds,
  };

  /// Counted since it started.
  int get rounds => _rounds;
  int _rounds = 0;

  /// Of the round under way, or of getting ready, from 0 to 1. Changes many
  /// times a second; the listeners are told only when something else does.
  ValueListenable<double> get progress => _progress;
  final _progress = ValueNotifier<double>(0);

  /// The phone has to stay awake for it.
  bool get isActive => _timer != null;

  /// Of the part under way.
  int get secondsLeft => max(1, ((_length - _elapsed) / 1000).ceil());

  Timer? _timer;
  int _ticks = 0;

  /// Of the part under way, in milliseconds.
  int _elapsed = 0;

  int get _length =>
      _stage == HandsFreeStage.ready
          ? readySeconds * 1000
          : (_isReciting ? recite : act).inMilliseconds;

  /// From getting ready, or on from where it was paused.
  void start() {
    if (_stage == HandsFreeStage.paused) _stage = HandsFreeStage.running;
    _timer?.cancel();
    _ticks = 0;
    _timer = Timer.periodic(_step, _onTick);
    notifyListeners();
  }

  void skipReady() {
    if (_stage == HandsFreeStage.ready) _beginRound();
  }

  void pause() {
    if (_stage != HandsFreeStage.running) return;
    _stage = HandsFreeStage.paused;
    _stop();
  }

  /// Puts the number right by hand, while paused.
  void correct(int by) {
    _rounds = max(0, _rounds + by);
    notifyListeners();
  }

  void _onTick(Timer timer) {
    final steps = min(timer.tick - _ticks, _mostSteps);
    _ticks = timer.tick;
    final before = secondsLeft;
    _elapsed += steps * _step.inMilliseconds;
    if (_elapsed >= _length) {
      if (_stage == HandsFreeStage.ready) {
        _beginRound();
      } else if (_isReciting && act > Duration.zero) {
        _isReciting = false;
        _elapsed = 0;
        onClick();
        notifyListeners();
      } else {
        _endRound();
      }
      return;
    }
    _showProgress();
    if (secondsLeft != before) notifyListeners();
  }

  void _showProgress() {
    final part = min(1.0, _elapsed / _length);
    _progress.value = _isReciting ? part * split : split + part * (1 - split);
  }

  /// Another time for a part. With [keepsPlace] the part under way stays as far
  /// along as it was, rather than as many seconds.
  void setTimes({
    required Duration recite,
    required Duration act,
    bool keepsPlace = false,
  }) {
    final before = _length;
    this.recite = recite;
    this.act = act;
    if (keepsPlace) _elapsed = _elapsed * _length ~/ before;
    if (_stage != HandsFreeStage.done) _showProgress();
    notifyListeners();
  }

  void _beginRound() {
    _stage = HandsFreeStage.running;
    _isReciting = true;
    _elapsed = 0;
    _progress.value = 0;
    _rounds % bellEvery == 0 ? onBell() : onClick();
    onBegin?.call();
    notifyListeners();
  }

  void _endRound() {
    _rounds++;
    onRound();
    if (target == 0 || _rounds < target) return _beginRound();
    _stage = HandsFreeStage.done;
    _progress.value = 1;
    onBell();
    _timer?.cancel();
    _timer = Timer.periodic(_betweenLastBells, (timer) {
      // Awake a little longer, for the last one to sound.
      timer.tick < 3 ? onBell() : _stop();
    });
    notifyListeners();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _progress.dispose();
    super.dispose();
  }
}
