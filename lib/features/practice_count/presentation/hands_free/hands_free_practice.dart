import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/practice_language_button.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/mala/presentation/providers/mala_providers.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_background.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_ring.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_run.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_setup.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/services/practice_voice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_beads.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_voice_control.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A practice whose rounds count by themselves: set it up, get ready, and
/// practise to the bell. The number can be read from the floor.
class HandsFreePractice extends ConsumerStatefulWidget {
  const HandsFreePractice({
    super.key,
    required this.title,
    required this.count,
    required this.counter,
    required this.words,
    required this.settings,
    required this.text,
    this.voice,
    this.picture,
    required this.onClose,
    required this.onFinish,
  });

  final String title;
  final PracticeCount count;
  final PracticeCountNotifier counter;

  final HandsFreeWords words;
  final HandsFreeSettingsProvider settings;

  /// What is recited, on a dark ground.
  final Widget text;

  /// Recites it. While it is on, a round lasts as long as it does, and it is
  /// heard in place of the clicks.
  final PracticeVoiceSettings? voice;

  /// In the ring, with the number below it. Without one the number is there.
  final Widget Function(HandsFreeRun run)? picture;
  final VoidCallback onClose;

  /// To the dedication.
  final VoidCallback onFinish;

  @override
  ConsumerState<HandsFreePractice> createState() => _HandsFreePracticeState();
}

class _HandsFreePracticeState extends ConsumerState<HandsFreePractice> {
  /// The one that keeps the phone awake now.
  HandsFreeBackground? _background;

  /// Null while it is being set up.
  HandsFreeRun? _run;

  PracticeVoice? _voice;
  bool _voiceIsOn = false;
  double _speed = 1;

  /// How long the voice takes; null when it isn't heard.
  Duration? get _voiceTime {
    final length = _voice?.length.value;
    return _voiceIsOn && length != null ? length * (1 / _speed) : null;
  }

  @override
  void initState() {
    super.initState();
    final settings = widget.voice;
    if (settings == null) return;
    _voice = ref.read(settings.voice)?..length.addListener(_onVoice);
    _voiceIsOn = ref.read(settings.isOn);
    _speed = ref.read(settings.speed);
    _voice?.setSpeed(_speed);
  }

  @override
  void dispose() {
    _voice
      ?..length.removeListener(_onVoice)
      ..pause();
    _setAwake(false);
    _run?.dispose();
    super.dispose();
  }

  void _start() {
    final settings = ref.read(widget.settings);
    final bell = ref.read(fourThoughtsBellProvider);
    final click = ref.read(malaSoundPlayerProvider);
    _run?.dispose();
    final run = HandsFreeRun(
      recite: _voiceTime ?? Duration(seconds: settings.recite),
      act: Duration(seconds: settings.act),
      target: settings.target,
      bellEvery: settings.countsMantras ? PracticeCount.mala : 1,
      onBell: () => unawaited(bell.play()),
      onClick: () {
        if (_voiceTime == null) click.play();
      },
      onBegin: () {
        if (_voiceTime != null) _voice?.playOnce();
      },
      onRound: () => widget.counter.add(1),
    );
    _run = run;
    run
      ..addListener(_onRun)
      ..start();
  }

  void _onRun() {
    _setAwake(_run?.isActive ?? false);
    if (_run?.stage != HandsFreeStage.running) _voice?.pause();
    setState(() {});
  }

  void _resume(HandsFreeRun run) {
    run.start();
    if (_voiceTime != null) _voice?.playOnce(from: run.progress.value);
  }

  /// It was loaded, turned on or off, or given another speed.
  void _onVoice({bool goesOn = false}) {
    if (_run case final run?) {
      final settings = ref.read(widget.settings);
      run.setTimes(
        recite: _voiceTime ?? Duration(seconds: settings.recite),
        act: Duration(seconds: settings.act),
        keepsPlace: run.stage != HandsFreeStage.ready,
      );
      if (_voiceTime == null) {
        _voice?.pause();
      } else if (!goesOn && run.stage == HandsFreeStage.running) {
        _voice?.playOnce(from: run.progress.value);
      }
    }
    setState(() {});
  }

  void _setAwake(bool awake) {
    if (awake == (_background != null)) return;
    if (awake) {
      ReelWakelock.hold(this);
      final background = ref.read(handsFreeBackgroundProvider);
      _background = background;
      background.start(title: widget.title, onStopped: () => _run?.pause());
    } else {
      ReelWakelock.release(this);
      _background?.stop();
      _background = null;
    }
  }

  void _setSeconds(HandsFreeRun run, {int? recite, int? act}) {
    final settings = ref
        .read(widget.settings)
        .copyWith(recite: recite, act: act);
    ref.read(widget.settings.notifier).set(settings);
    run.setTimes(
      recite: _voiceTime ?? Duration(seconds: settings.recite),
      act: Duration(seconds: settings.act),
    );
  }

  void _correct(HandsFreeRun run, int by) {
    by > 0 ? widget.counter.add(by) : widget.counter.undo();
    run.correct(by);
  }

  @override
  Widget build(BuildContext context) {
    // Kept while this is open: they would go away unused.
    ref
      ..watch(fourThoughtsBellProvider)
      ..watch(malaSoundPlayerProvider)
      ..watch(handsFreeBackgroundProvider);
    final voice = widget.voice;
    if (voice != null) {
      ref
        ..watch(voice.voice)
        ..listen(voice.isOn, (_, isOn) {
          _voiceIsOn = isOn;
          _onVoice();
        })
        ..listen(voice.speed, (_, speed) {
          _speed = speed;
          _voice?.setSpeed(speed);
          _onVoice(goesOn: true);
        });
    }
    final run = _run;
    final settings = ref.watch(widget.settings);
    if (run == null) {
      return HandsFreeSetup(
        words: widget.words,
        settings: widget.settings,
        voice: _voice == null ? null : voice,
        voiceTime: _voiceTime,
        onStart: _start,
        onBack: widget.onClose,
      );
    }
    final l10n = context.l10n;
    final stage = run.stage;
    final recite =
        widget.words.reciting ?? widget.words.recite ?? l10n.hands_free_recite;
    final actNow = widget.words.actNow ?? widget.words.act;
    final picture = widget.picture;
    final colors = FourThoughtsColors.of(context);
    final countsMantras = settings.countsMantras;
    return DefaultTextStyle.merge(
      style: TextStyle(color: colors.text),
      child: FourThoughtsPage(
        color: colors.ground,
        fills: true,
        sidePadding: PracticePage.sidePadding,
        leading: FourThoughtsRoundButton(
          icon: AppAssets.x,
          label: l10n.four_thoughts_leave,
          onPressed: widget.onClose,
        ),
        middle: Semantics(
          header: true,
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        trailing: PracticeLanguageButton(
          style: FourThoughtsRoundButton.style(context),
          iconSize: FourThoughtsRoundButton.iconSize,
        ),
        footer: _buildFooter(context, run),
        child: Column(
          children: [
            Expanded(
              child: _Circle(
                run,
                hasBeads: countsMantras,
                picture: picture?.call(run),
                child: picture == null ? _Number(run) : null,
              ),
            ),
            const SizedBox(height: 14),
            // Always as high, so that the circle never moves.
            _Line(
              height: 29,
              child: Text(
                switch (stage) {
                  HandsFreeStage.ready => l10n.hands_free_ready,
                  HandsFreeStage.running => run.isReciting ? recite : actNow,
                  HandsFreeStage.paused => l10n.four_thoughts_paused,
                  HandsFreeStage.done => l10n.hands_free_rest,
                },
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color:
                      stage == HandsFreeStage.running && run.isReciting
                          ? colors.goldText
                          : null,
                ),
              ),
            ),
            const SizedBox(height: 2),
            _Line(
              height: 20,
              child: Text(switch (stage) {
                HandsFreeStage.ready => l10n.hands_free_ready_hint,
                HandsFreeStage.running =>
                  countsMantras
                      ? _mala(context, run)
                      : run.isReciting && run.act > Duration.zero
                      ? l10n.hands_free_next_part(actNow, run.secondsLeft)
                      : l10n.hands_free_next_round(run.secondsLeft),
                HandsFreeStage.paused =>
                  widget.words.pausedHint ?? l10n.hands_free_paused_hint,
                HandsFreeStage.done => '\u00a0',
              }, style: TextStyle(fontSize: 14, color: colors.softText)),
            ),
            if (picture != null) ...[
              const SizedBox(height: 10),
              _Line(
                height: 46,
                child: _Number.line(
                  run,
                  countsMantras: countsMantras,
                  done: widget.words.roundsDone,
                ),
              ),
            ],
            const SizedBox(height: 18),
            // As high as the highest, so that the circle never moves.
            IndexedStack(
              alignment: Alignment.center,
              index: switch (stage) {
                HandsFreeStage.paused => 1,
                HandsFreeStage.done => 2,
                _ => 0,
              },
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    widget.text,
                    if (voice != null && _voice != null)
                      PracticeVoiceControl(voice),
                  ],
                ),
                _buildCorrections(context, run, settings.limits),
                const SizedBox.shrink(),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  /// Which mala it is. The bell is said while there is only one.
  String _mala(BuildContext context, HandsFreeRun run) {
    final l10n = context.l10n;
    final mala = run.rounds ~/ PracticeCount.mala + 1;
    return switch (run.target ~/ PracticeCount.mala) {
      0 => l10n.guru_yoga_mala(mala),
      1 => l10n.refuge_bell_at_mala,
      final malas => l10n.guru_yoga_mala_of(mala, malas),
    };
  }

  Widget _buildCorrections(
    BuildContext context,
    HandsFreeRun run,
    HandsFreeLimits limits,
  ) {
    final l10n = context.l10n;
    final words = widget.words;
    final canAdd = run.target == 0 || run.rounds < run.target - 1;
    // Its rounds are the latest additions, one by one, until midnight.
    final canTakeOff = run.rounds > 0 && widget.count.additions.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          HandsFreeStepRow(
            title: words.roundsTitle ?? l10n.hands_free_rounds_title,
            value: practiceNumber(context, run.rounds),
            lessLabel: words.fewerRounds ?? l10n.hands_free_fewer_rounds,
            moreLabel: words.moreRounds ?? l10n.hands_free_more_rounds,
            onLess: canTakeOff ? () => _correct(run, -1) : null,
            onMore: canAdd ? () => _correct(run, 1) : null,
          ),
          // As high as the other, so that the circle never moves.
          if (widget.voice case final voice? when _voiceTime != null)
            HandsFreeSpeedRow(voice)
          else
            HandsFreeTimeRow(
              title: words.recite ?? l10n.hands_free_recite,
              seconds: run.recite.inSeconds,
              limits: limits,
              onChanged: (seconds) => _setSeconds(run, recite: seconds),
            ),
          if (run.act > Duration.zero)
            HandsFreeTimeRow(
              title: words.act,
              seconds: run.act.inSeconds,
              onChanged: (seconds) => _setSeconds(run, act: seconds),
            ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, HandsFreeRun run) {
    final l10n = context.l10n;
    final count = widget.count;
    return Column(
      spacing: 10,
      children: [
        Text(
          l10n.hands_free_total(
            practiceNumber(context, count.today),
            practiceNumber(context, count.total),
            practiceNumber(context, count.goal),
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: FourThoughtsColors.of(context).softText,
          ),
        ),
        switch (run.stage) {
          HandsFreeStage.ready => _One(
            l10n.hands_free_start_now,
            run.skipReady,
          ),
          HandsFreeStage.running => _One(l10n.four_thoughts_pause, run.pause),
          HandsFreeStage.paused => _Two(
            quietLabel: l10n.refuge_finish,
            onQuiet: widget.onFinish,
            label: l10n.four_thoughts_resume,
            onPressed: () => _resume(run),
          ),
          HandsFreeStage.done => _Two(
            quietLabel:
                run.bellEvery == PracticeCount.mala
                    ? l10n.guru_yoga_more_malas(
                      run.target ~/ PracticeCount.mala,
                    )
                    : l10n.hands_free_again(
                      practiceNumber(context, run.target),
                    ),
            onQuiet: _start,
            label: l10n.hands_free_dedicate,
            onPressed: widget.onFinish,
          ),
        },
      ],
    );
  }
}

/// [child] on one line of [height], made smaller when it is too long.
class _Line extends StatelessWidget {
  const _Line({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(height),
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}

/// A ring that fills with every round, part by part, around [picture] or
/// [child]. Paused, the picture fades with the ring.
class _Circle extends StatelessWidget {
  const _Circle(this.run, {this.hasBeads = false, this.picture, this.child});

  final HandsFreeRun run;

  /// A bead for each mantra, in place of a ring for each round.
  final bool hasBeads;
  final Widget? picture;
  final Widget? child;

  static const _minSize = 170.0;
  static const _maxSize = 290.0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _minSize),
    // Positioned, it doesn't count when the page measures its height.
    child: Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxSize),
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: run.stage == HandsFreeStage.paused ? 0.5 : 1,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter:
                              hasBeads
                                  ? PracticeBeadsPainter(
                                    run.stage == HandsFreeStage.done
                                        ? PracticeCount.mala
                                        : run.rounds % PracticeCount.mala,
                                    colors: FourThoughtsColors.of(context),
                                  )
                                  : HandsFreeRingPainter(
                                    run.progress,
                                    split: run.split,
                                    colors: FourThoughtsColors.of(context),
                                  ),
                          child: Padding(
                            // The ring, and some space inside it.
                            padding: const EdgeInsets.all(21),
                            child: picture,
                          ),
                        ),
                      ),
                    ),
                    if (child case final child?) child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The rounds, or the seconds left to get ready: large in the ring, or on one
/// [line] below a picture.
class _Number extends StatelessWidget {
  const _Number(this.run) : isLine = false, countsMantras = false, done = null;
  const _Number.line(this.run, {required this.countsMantras, this.done})
    : isLine = true;

  final HandsFreeRun run;

  /// Shows how far the mala under way has come.
  final bool countsMantras;

  /// After the number at the end; that for rounds, when null.
  final String? done;
  final bool isLine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final (number, unit) = switch (run.stage) {
      HandsFreeStage.ready => (run.secondsLeft, l10n.hands_free_seconds_unit),
      HandsFreeStage.done => (run.rounds, done ?? l10n.hands_free_rounds_done),
      _ when countsMantras => (
        run.rounds % PracticeCount.mala,
        l10n.hands_free_of(practiceNumber(context, PracticeCount.mala)),
      ),
      _ when run.target == 0 => (run.rounds, l10n.hands_free_rounds_unit),
      _ => (
        run.rounds,
        l10n.hands_free_of(practiceNumber(context, run.target)),
      ),
    };
    final texts = [
      Text(
        practiceNumber(context, number),
        style: fourThoughtsTitleStyle(
          context,
          size: isLine ? 38 : 104,
          color: colors.text,
        ),
      ),
      Text(unit, style: TextStyle(fontSize: 17, color: colors.softText)),
    ];
    return isLine
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 6,
          children: texts,
        )
        : Padding(
          padding: const EdgeInsets.all(36),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(children: texts),
          ),
        );
  }
}

class _One extends StatelessWidget {
  const _One(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 170),
    child: FourThoughtsButton.outlined(
      label: label,
      compact: true,
      onPressed: onPressed,
    ),
  );
}

class _Two extends StatelessWidget {
  const _Two({
    required this.quietLabel,
    required this.onQuiet,
    required this.label,
    required this.onPressed,
  });

  final String quietLabel;
  final VoidCallback onQuiet;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: FourThoughtsButton.outlined(
          label: quietLabel,
          compact: true,
          onPressed: onQuiet,
        ),
      ),
      Expanded(
        child: FourThoughtsButton(
          label: label,
          compact: true,
          onPressed: onPressed,
        ),
      ),
    ],
  );
}

/// Opens it, from the page where rounds are counted by hand.
class HandsFreeButton extends StatelessWidget {
  const HandsFreeButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: const Icon(AppAssets.headphones, size: 17),
    label: Text(
      context.l10n.hands_free,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
    style: TextButton.styleFrom(
      backgroundColor: fourThoughtsGold.withValues(alpha: 0.35),
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
