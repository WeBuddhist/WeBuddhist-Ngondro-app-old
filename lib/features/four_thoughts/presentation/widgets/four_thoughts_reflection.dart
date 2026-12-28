import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_whole_image.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/timer/presentation/services/timer_sound_player.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';

/// The thoughts one after the other, each for [time]. Then a bell sounds, the
/// folded hands rise, and the next one waits until they are ready. The time
/// runs on under the whole image, and stops while the app is out of view.
class FourThoughtsReflection extends StatefulWidget {
  const FourThoughtsReflection({
    super.key,
    required this.firstThought,
    required this.time,
    required this.imageAsset,
    required this.bell,
    required this.onThoughtDone,
    required this.onFinished,
    required this.onLeave,
  });

  final int firstThought;
  final Duration time;
  final String imageAsset;
  final TimerBellPlayer bell;

  /// The time for a thought is up; told how many are done now.
  final ValueChanged<int> onThoughtDone;
  final VoidCallback onFinished;
  final VoidCallback onLeave;

  @override
  State<FourThoughtsReflection> createState() => _FourThoughtsReflectionState();
}

class _FourThoughtsReflectionState extends State<FourThoughtsReflection>
    with SingleTickerProviderStateMixin {
  late int _thought = widget.firstThought;
  late final AnimationController _time;
  late final AppLifecycleListener _lifecycle;
  bool _imageOpen = false;

  /// Stays as it is from one thought to the next.
  bool _showEnglish = false;

  /// Stopped by leaving the app, not by the button.
  bool _stoppedByLeaving = false;

  bool get _ready => _time.isCompleted;
  bool get _isLast => _thought == fourThoughts.length - 1;

  @override
  void initState() {
    super.initState();
    unawaited(widget.bell.init());
    _time = AnimationController(
      vsync: this,
      duration: widget.time,
      // A minute stays a minute with animations off.
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_onTimeStatus);
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (!_time.isAnimating) return;
        _stoppedByLeaving = true;
        _pause();
      },
      onShow: () {
        if (_stoppedByLeaving) setState(_run);
      },
    );
    _run();
  }

  @override
  void dispose() {
    ReelWakelock.release(this);
    _lifecycle.dispose();
    _time.dispose();
    super.dispose();
  }

  void _run() {
    _stoppedByLeaving = false;
    ReelWakelock.hold(this);
    _time.forward();
  }

  void _pause() {
    ReelWakelock.release(this);
    setState(_time.stop);
  }

  void _onTimeStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    ReelWakelock.release(this);
    unawaited(widget.bell.play());
    setState(() {});
    widget.onThoughtDone(_thought + 1);
  }

  void _onMainButton() {
    if (!_ready) {
      _time.isAnimating ? _pause() : setState(_run);
    } else if (_isLast) {
      widget.onFinished();
    } else {
      setState(() {
        _thought++;
        _time.value = 0;
        _run();
      });
    }
  }

  void _setImageOpen(bool open) => setState(() => _imageOpen = open);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final thought = fourThoughts[_thought];
    final bars = FourThoughtsBars(
      done: _ready ? _thought + 1 : _thought,
      current: _thought,
      label: l10n.four_thoughts_position(_thought + 1),
      height: 6,
    );

    return PopScope(
      canPop: !_imageOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setImageOpen(false);
      },
      child:
          _imageOpen
              ? FourThoughtsPage(
                color: fourThoughtsBackground,
                scrolls: false,
                leading: FourThoughtsRoundButton(
                  icon: AppAssets.x,
                  label: l10n.four_thoughts_show_verse,
                  onPressed: () => _setImageOpen(false),
                ),
                middle: bars,
                child: FourThoughtsWholeImage(
                  asset: widget.imageAsset,
                  thought: thought,
                ),
              )
              : FourThoughtsPage(
                color: fourThoughtsBackground,
                scrollKey: ValueKey(_thought),
                fills: true,
                leading: FourThoughtsRoundButton(
                  icon: AppAssets.x,
                  label: l10n.four_thoughts_leave,
                  onPressed: widget.onLeave,
                ),
                middle: bars,
                footer: _buildFooter(context),
                child: _ThoughtBody(
                  thought: thought,
                  time: _time,
                  ready: _ready,
                  imageAsset: widget.imageAsset,
                  showEnglish: _showEnglish,
                  onToggleEnglish:
                      () => setState(() => _showEnglish = !_showEnglish),
                  onOpenImage: () => _setImageOpen(true),
                ),
              ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final l10n = context.l10n;
    final running = _time.isAnimating;
    // The line above the button keeps its place while there is nothing to say,
    // so the button never moves.
    final status =
        _ready
            ? l10n.four_thoughts_stay
            : running
            ? ''
            : l10n.four_thoughts_paused;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: fourThoughtsSecondaryText,
              ),
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 170),
            child:
                _ready
                    ? FourThoughtsButton(
                      label:
                          _isLast
                              ? l10n.four_thoughts_dedicate
                              : l10n.four_thoughts_next,
                      compact: true,
                      onPressed: _onMainButton,
                    )
                    : FourThoughtsButton.outlined(
                      label:
                          running
                              ? l10n.four_thoughts_pause
                              : l10n.four_thoughts_resume,
                      compact: true,
                      onPressed: _onMainButton,
                    ),
          ),
        ],
      ),
    );
  }
}

class _ThoughtBody extends StatelessWidget {
  const _ThoughtBody({
    required this.thought,
    required this.time,
    required this.ready,
    required this.imageAsset,
    required this.showEnglish,
    required this.onToggleEnglish,
    required this.onOpenImage,
  });

  final FourThought thought;
  final Animation<double> time;
  final bool ready;
  final String imageAsset;
  final bool showEnglish;
  final VoidCallback onToggleEnglish;
  final VoidCallback onOpenImage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = fourThoughtsSecondaryText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The circle takes the room the words leave it.
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _TimeCircle.minSize),
            // Positioned, it doesn't count when the page measures its height.
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Center(
                    child: _TimeCircle(
                      time: time,
                      ready: ready,
                      imageAsset: imageAsset,
                      onTap: onOpenImage,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // As high as the longest of the words, so the circle stays in its place
        // from one language, and one thought, to the next.
        IndexedStack(
          alignment: Alignment.topCenter,
          index: fourThoughts.indexOf(thought) * 2 + (showEnglish ? 1 : 0),
          children: [
            for (final thought in fourThoughts) ...[
              _Words(thought: thought, english: false),
              _Words(thought: thought, english: true),
            ],
          ],
        ),
        Center(
          child: TextButton(
            onPressed: onToggleEnglish,
            style: TextButton.styleFrom(
              foregroundColor: english,
              minimumSize: const Size(48, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              showEnglish
                  ? l10n.four_thoughts_show_tibetan
                  : l10n.four_thoughts_show_english,
              style: TextStyle(
                fontSize: 14,
                decoration: TextDecoration.underline,
                decorationColor: english,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A thought's heading and verse, in Tibetan or in English.
class _Words extends StatelessWidget {
  const _Words({required this.thought, required this.english});

  final FourThought thought;
  final bool english;

  @override
  Widget build(BuildContext context) {
    final locale = Locale(english ? 'en' : 'bo');
    final englishStyle = TextStyle(
      fontFamily: AppFontConfig.getFontFamily('en', FontType.content),
      height: 1.45,
    );
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            english
                ? thought.name
                : withTibetanLineBreakOpportunities(thought.heading),
            locale: locale,
            textAlign: TextAlign.center,
            style:
                english
                    ? englishStyle.copyWith(
                      fontSize: 21,
                      color: fourThoughtsTibetanStyle.color,
                    )
                    : fourThoughtsTibetanStyle.copyWith(
                      fontSize: 22,
                      height: AppFontConfig.tibetanCompactLineHeight,
                    ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          english
              ? thought.meaning
              : withTibetanLineBreakOpportunities(thought.verse.join('\n')),
          locale: locale,
          textAlign: TextAlign.center,
          style:
              english
                  ? englishStyle.copyWith(
                    fontSize: 15,
                    color: fourThoughtsSecondaryText,
                  )
                  : fourThoughtsTibetanStyle.copyWith(
                    fontSize: 18,
                    height: 1.6,
                  ),
        ),
      ],
    );
  }
}

/// The image in a ring that fills as the time passes; then the folded hands rise
/// over it. A tap opens it whole. As large as the space allows, within limits.
class _TimeCircle extends StatelessWidget {
  const _TimeCircle({
    required this.time,
    required this.ready,
    required this.imageAsset,
    required this.onTap,
  });

  final Animation<double> time;
  final bool ready;
  final String imageAsset;
  final VoidCallback onTap;

  static const minSize = 150.0;
  static const _maxSize = 240.0;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final image = RepaintBoundary(
      child: CustomPaint(
        painter: _RingPainter(time),
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ClipOval(
              child: AnimatedOpacity(
                opacity: ready ? 0.35 : 1,
                duration:
                    still ? Duration.zero : const Duration(milliseconds: 800),
                child: FourThoughtsImage(
                  asset: imageAsset,
                  fit: BoxFit.cover,
                  // On the main figure.
                  alignment: const Alignment(0, -0.2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final circle = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxSize),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            image,
            if (ready)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration:
                    still ? Duration.zero : const Duration(milliseconds: 2600),
                curve: Curves.easeOutCubic,
                builder:
                    (_, value, child) => Transform.translate(
                      offset: Offset(0, 420 * (1 - value)),
                      child: Opacity(opacity: value, child: child),
                    ),
                child: const FractionallySizedBox(
                  widthFactor: 0.56,
                  heightFactor: 0.62,
                  child: FittedBox(child: FourThoughtsHands(width: 140)),
                ),
              ),
          ],
        ),
      ),
    );
    if (imageAsset.isEmpty) return circle;
    return Tooltip(
      message: context.l10n.four_thoughts_show_image,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: circle,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  static const _width = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_width / 2);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width
          ..color = fourThoughtsTrack;
    canvas.drawOval(ring, paint);
    canvas.drawArc(
      ring,
      -pi / 2,
      2 * pi * time.value,
      false,
      paint..color = fourThoughtsGold,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.time != time;
}
