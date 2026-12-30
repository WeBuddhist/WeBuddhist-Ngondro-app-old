import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/guru_yoga/domain/guru_yoga_text.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/providers/guru_yoga_providers.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_practice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/services/practice_voice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_beads.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_choices.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_counting_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_voice_control.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The mantra, and below it a mala to tap: after each mantra, or after each
/// mala said on beads of one's own. A voice repeats the mantra meanwhile, unless
/// it is turned off. The screen stays on.
class GuruYogaCounting extends ConsumerStatefulWidget {
  const GuruYogaCounting({
    super.key,
    required this.count,
    required this.onCount,
    required this.onUndo,
    required this.onAddByHand,
    required this.onHandsFree,
    required this.onFinish,
    required this.onLeave,
  });

  final PracticeCount count;

  /// Given how many mantras.
  final ValueChanged<int> onCount;
  final VoidCallback onUndo;
  final VoidCallback onAddByHand;
  final VoidCallback onHandsFree;
  final VoidCallback onFinish;
  final VoidCallback onLeave;

  @override
  ConsumerState<GuruYogaCounting> createState() => _GuruYogaCountingState();
}

class _GuruYogaCountingState extends ConsumerState<GuruYogaCounting> {
  static const _amounts = [1, PracticeCount.mala];

  PracticeVoice? _voice;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ReelWakelock.hold(this);
    _voice = ref.read(guruYogaVoiceProvider)
      ?..setSpeed(ref.read(guruYogaVoice.speed));
    _lifecycle = AppLifecycleListener(
      onHide: () => _voice?.pause(),
      onShow: _repeat,
    );
    // Once hands-free, where people may come from, has let go of it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _repeat();
    });
  }

  void _repeat() {
    if (ref.read(guruYogaVoice.isOn)) _voice?.repeat();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _voice?.pause();
    ReelWakelock.release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = ref.watch(guruYogaTapProvider);
    ref
      ..watch(guruYogaVoiceProvider)
      ..listen(guruYogaVoice.isOn, (_, isOn) {
        isOn ? _voice?.repeat() : _voice?.pause();
      })
      ..listen(guruYogaVoice.speed, (_, speed) => _voice?.setSpeed(speed));
    final hint =
        amount == 1
            ? l10n.vajrasattva_tap_after
            : l10n.guru_yoga_tap_after_mala;
    return PracticeCountingPage(
      title: l10n.guru_yoga_title,
      count: widget.count,
      face: _Mala(widget.count, hint: hint),
      countLabel: l10n.guru_yoga_count(
        practiceNumber(context, amount),
        practiceNumber(context, widget.count.today),
      ),
      onCount: () => widget.onCount(amount),
      onUndo: widget.onUndo,
      onAddByHand: widget.onAddByHand,
      onFinish: widget.onFinish,
      onLeave: widget.onLeave,
      cards: [
        PracticeCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            spacing: 10,
            children: [
              const GuruYogaMantra(),
              if (_voice != null) PracticeVoiceControl(guruYogaVoice),
            ],
          ),
        ),
        PracticeCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 3,
                child: Semantics(
                  container: true,
                  label: l10n.guru_yoga_tap_counts,
                  child: PracticeChoices(
                    labels: [
                      l10n.guru_yoga_one_mantra,
                      l10n.guru_yoga_malas(1),
                    ],
                    selected: amount == 1 ? 0 : 1,
                    onSelected: [
                      for (final amount in _amounts)
                        () => ref
                            .read(guruYogaTapProvider.notifier)
                            .choose(amount),
                    ],
                  ),
                ),
              ),
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: HandsFreeButton(onPressed: widget.onHandsFree),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The one that is counted, in gold.
class GuruYogaMantra extends StatelessWidget {
  const GuruYogaMantra({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: PracticeTwoTexts(
      tibetan: guruYogaMantra,
      other: guruYogaMantraPronunciation,
      tibetanSize: 30,
      otherSize: 17,
      color: practiceAccent(context, gold: true),
    ),
  );
}

/// Today's number in a ring of beads, and how far it has come.
class _Mala extends StatelessWidget {
  const _Mala(this.count, {required this.hint});

  final PracticeCount count;
  final String hint;

  static const _maxSize = 270.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final soft = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);
    return Column(
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 150),
            // Positioned, it doesn't count when the page measures its height.
            child: Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _maxSize),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: CustomPaint(
                          painter: PracticeBeadsPainter(
                            (count.malaProgress * PracticeCount.mala).round(),
                            colors: FourThoughtsColors.of(context),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(34),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                children: [
                                  Text(
                                    practiceNumber(context, count.today),
                                    style: fourThoughtsTitleStyle(
                                      context,
                                      size: 68,
                                      color: practiceAccent(context),
                                    ),
                                  ),
                                  Text(
                                    l10n.refuge_today_label,
                                    style: TextStyle(fontSize: 14, color: soft),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.refuge_total(
            practiceNumber(context, count.total),
            practiceNumber(context, count.goal),
          ),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: soft),
        ),
        const SizedBox(height: 2),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: practiceAccent(context, gold: true),
          ),
        ),
      ],
    );
  }
}
