import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/practice_language_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_recording.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_whole_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/practice_language_button.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/timer/presentation/services/timer_sound_player.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The thoughts one after the other, each with its recording. When it has ended
/// a bell sounds, and the next one waits until they are ready; Skip goes on
/// before that. The recording runs on under the whole image, and stops while the
/// app is out of view. A thought without a recording is only read.
class FourThoughtsReflection extends StatefulWidget {
  const FourThoughtsReflection({
    super.key,
    required this.firstThought,
    required this.recording,
    required this.audio,
    required this.imageAsset,
    required this.bell,
    required this.onThoughtDone,
    required this.onFinished,
    required this.onLeave,
  });

  final int firstThought;
  final FourThoughtsRecording recording;

  /// A file for each thought.
  final List<String> audio;
  final String imageAsset;
  final TimerBellPlayer bell;

  /// A recording has ended or was skipped; told how many thoughts are done now.
  final ValueChanged<int> onThoughtDone;
  final VoidCallback onFinished;
  final VoidCallback onLeave;

  @override
  State<FourThoughtsReflection> createState() => _FourThoughtsReflectionState();
}

class _FourThoughtsReflectionState extends State<FourThoughtsReflection> {
  late int _thought = widget.firstThought;
  late final AppLifecycleListener _lifecycle;
  bool _imageOpen = false;

  /// Stopped by leaving the app, not by the button.
  bool _stoppedByLeaving = false;

  FourThoughtsRecording get _recording => widget.recording;
  bool get _hasRecording => _thought < widget.audio.length;
  bool get _playing =>
      _hasRecording && _recording.status.value == RecordingStatus.playing;
  bool get _ready =>
      !_hasRecording || _recording.status.value == RecordingStatus.ended;
  bool get _isLast => _thought == fourThoughts.length - 1;

  @override
  void initState() {
    super.initState();
    unawaited(widget.bell.init());
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (!_playing) return;
        _stoppedByLeaving = true;
        _recording.pause();
      },
      onShow: () {
        if (!_stoppedByLeaving) return;
        _stoppedByLeaving = false;
        _recording.resume();
      },
    );
    _startThought();
    _recording.status.addListener(_onStatus);
  }

  @override
  void dispose() {
    _recording.status.removeListener(_onStatus);
    _recording.pause();
    ReelWakelock.release(this);
    _lifecycle.dispose();
    super.dispose();
  }

  void _startThought() {
    if (_hasRecording) {
      _recording.start(widget.audio[_thought]);
      ReelWakelock.hold(this);
    } else {
      _recording.pause();
    }
  }

  /// Also when something else stops it: a call, or headphones pulled out.
  void _onStatus() {
    _playing ? ReelWakelock.hold(this) : ReelWakelock.release(this);
    if (_hasRecording && _ready) {
      unawaited(widget.bell.play());
      widget.onThoughtDone(_thought + 1);
    }
    setState(() {});
  }

  /// To the next thought, or the dedication after the last.
  void _goOn() {
    widget.onThoughtDone(_thought + 1);
    if (_isLast) return widget.onFinished();
    setState(() {
      _thought++;
      _startThought();
    });
  }

  void _setImageOpen(bool open) => setState(() => _imageOpen = open);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final thought = fourThoughts[_thought];
    final bars = FourThoughtsBars(
      done: _ready ? _thought + 1 : _thought,
      current: _thought,
      label: l10n.four_thoughts_position(_thought + 1),
      height: 4,
    );

    return PopScope(
      canPop: !_imageOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setImageOpen(false);
      },
      child:
          _imageOpen
              ? FourThoughtsPage(
                color: colors.ground,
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
                color: colors.ground,
                scrollKey: ValueKey(_thought),
                fills: true,
                leading: FourThoughtsRoundButton(
                  icon: AppAssets.x,
                  label: l10n.four_thoughts_leave,
                  onPressed: widget.onLeave,
                ),
                middle: bars,
                trailing: PracticeLanguageButton(
                  style: FourThoughtsRoundButton.style(context),
                  iconSize: FourThoughtsRoundButton.iconSize,
                ),
                footer: _buildFooter(context),
                child: _ThoughtBody(
                  thought: thought,
                  progress: _hasRecording ? _recording.progress : null,
                  imageAsset: widget.imageAsset,
                  onOpenImage: () => _setImageOpen(true),
                ),
              ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final running = _playing;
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
              style: TextStyle(fontSize: 14, color: colors.softText),
            ),
          ),
          const SizedBox(height: 6),
          if (_ready)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 170),
              child: FourThoughtsButton(
                label:
                    _isLast
                        ? l10n.four_thoughts_dedicate
                        : l10n.four_thoughts_next,
                compact: true,
                onPressed: _goOn,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // As wide as Skip, so that Pause stays in the middle.
                const Expanded(child: SizedBox.shrink()),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 140),
                  child: FourThoughtsButton.outlined(
                    label:
                        running
                            ? l10n.four_thoughts_pause
                            : l10n.four_thoughts_resume,
                    compact: true,
                    onPressed: running ? _recording.pause : _recording.resume,
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _goOn,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.softText,
                      ),
                      child: Text(
                        l10n.four_thoughts_skip,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ThoughtBody extends ConsumerWidget {
  const _ThoughtBody({
    required this.thought,
    required this.progress,
    required this.imageAsset,
    required this.onOpenImage,
  });

  final FourThought thought;

  /// Of the recording, when there is one.
  final ValueListenable<double>? progress;
  final String imageAsset;
  final VoidCallback onOpenImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showEnglish = ref.watch(practiceInEnglishProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The image takes the room the words leave it.
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _ProgressImage.minHeight,
            ),
            // Positioned, it doesn't count when the page measures its height.
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Center(
                    child: _ProgressImage(
                      progress: progress,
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
        // As high as the longest of the words, so the image stays in its place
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
    final colors = FourThoughtsColors.of(context);
    final tibetanStyle = fourThoughtsTibetanStyle.copyWith(color: colors.text);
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
                    ? englishStyle.copyWith(fontSize: 21, color: colors.text)
                    : tibetanStyle.copyWith(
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
                  ? englishStyle.copyWith(fontSize: 15, color: colors.softText)
                  : tibetanStyle.copyWith(fontSize: 18, height: 1.6),
        ),
      ],
    );
  }
}

/// The image, with a line around it that fills as the recording goes on. A tap
/// opens it whole. As large as the space allows, within limits.
class _ProgressImage extends StatelessWidget {
  const _ProgressImage({
    required this.progress,
    required this.imageAsset,
    required this.onTap,
  });

  final ValueListenable<double>? progress;
  final String imageAsset;
  final VoidCallback onTap;

  static const minHeight = 150.0;
  static const _maxHeight = 380.0;

  /// Upright, like the painting: its width for its height.
  static const _shape = 3 / 4;

  /// Pushes the painting's own border off the sides.
  static const _zoom = 1.07;

  /// Between the image and the line around it.
  static const _gap = 5.0;

  @override
  Widget build(BuildContext context) {
    const inset = FourThoughtsEdgePainter.width + _gap;
    Widget image = ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: _maxHeight),
      child: AspectRatio(
        aspectRatio: _shape,
        child: Padding(
          padding: const EdgeInsets.all(inset),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              FourThoughtsEdgePainter.radius - inset,
            ),
            child: Transform.scale(
              scale: _zoom,
              child: FourThoughtsImage(
                asset: imageAsset,
                fit: BoxFit.cover,
                // On the main figure.
                alignment: const Alignment(0, -0.1),
              ),
            ),
          ),
        ),
      ),
    );
    if (progress case final progress?) {
      image = CustomPaint(
        painter: FourThoughtsEdgePainter(
          progress,
          colors: FourThoughtsColors.of(context),
        ),
        child: RepaintBoundary(child: image),
      );
    }
    image = RepaintBoundary(child: image);
    if (imageAsset.isEmpty) return image;
    return Tooltip(
      message: context.l10n.four_thoughts_show_image,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: image,
        ),
      ),
    );
  }
}
