import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_practice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_setup.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_counting.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_prayer.dart';
import 'package:flutter_pecha/features/refuge/presentation/providers/refuge_count_provider.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_counting.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_ending.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _Stage { counting, wholeImage, handsFree, addByHand, edit, ending }

/// Refuge and prostrations: one tap for each round of the prayer said with a
/// prostration. The first time, it asks where to begin.
class RefugeScreen extends ConsumerStatefulWidget {
  const RefugeScreen({
    super.key,
    this.entry = PracticeEntry.practice,
    this.imageAsset = Brand.fourThoughtsImage,
  });

  /// Opened from Home at a page of its own, it closes after that.
  final PracticeEntry entry;
  final String imageAsset;

  @override
  ConsumerState<RefugeScreen> createState() => _RefugeScreenState();
}

class _RefugeScreenState extends ConsumerState<RefugeScreen>
    with PracticeCounting {
  late _Stage _stage = switch (widget.entry) {
    PracticeEntry.practice => _Stage.counting,
    PracticeEntry.addByHand => _Stage.addByHand,
    PracticeEntry.edit => _Stage.edit,
  };

  @override
  PracticeCountProvider get countProvider => refugeCountProvider;

  void _show(_Stage stage) => setState(() => _stage = stage);

  void _start(int soFar, int goal) {
    counter.start(soFar: soFar, goal: goal);
    _show(_Stage.counting);
  }

  void _addByHand(int rounds) {
    addByHand(rounds);
    _leaveAddByHand();
  }

  void _leaveAddByHand() =>
      widget.entry == PracticeEntry.addByHand
          ? close()
          : _show(_Stage.counting);

  void _finish(PracticeCount count) =>
      count.today > 0 ? _show(_Stage.ending) : close();

  @override
  Widget build(BuildContext context) {
    final count = watchCount();
    final isStarted = count != null && count.isStarted;
    final closesOnBack =
        !isStarted ||
        _stage == _Stage.counting ||
        _stage == _Stage.edit ||
        (_stage == _Stage.addByHand && widget.entry == PracticeEntry.addByHand);

    return PopScope(
      canPop: closesOnBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_Stage.counting);
      },
      child: Scaffold(
        body:
            count == null
                ? const SizedBox.expand()
                : isStarted
                ? _buildStage(count)
                : PracticeSetup(
                  title: context.l10n.refuge_title,
                  soFarLabel: context.l10n.refuge_so_far,
                  startLabel: context.l10n.refuge_start,
                  onStart: _start,
                  onClose: close,
                ),
      ),
    );
  }

  Widget _buildStage(PracticeCount count) => switch (_stage) {
    _Stage.counting || _Stage.wholeImage => RefugeCounting(
      count: count,
      imageAsset: widget.imageAsset,
      imageOpen: _stage == _Stage.wholeImage,
      onImageOpen: (open) => _show(open ? _Stage.wholeImage : _Stage.counting),
      onRound: countOne,
      onUndo: counter.undo,
      onAddByHand: () => _show(_Stage.addByHand),
      onHandsFree: () => _show(_Stage.handsFree),
      onFinish: () => _finish(count),
      onLeave: close,
    ),
    _Stage.handsFree => HandsFreePractice(
      title: context.l10n.refuge_short_title,
      count: count,
      counter: counter,
      words: HandsFreeWords(
        act: context.l10n.refuge_hands_free_act,
        actHint: context.l10n.refuge_hands_free_act_hint,
        soundHint: context.l10n.refuge_hands_free_sound_hint,
      ),
      settings: refugeHandsFreeProvider,
      text: PracticeTwoTexts(
        tibetan: refugePrayer.join('\n'),
        tibetanSize: 19,
        other: refugePrayerMeaning,
        otherSize: 16,
        color: FourThoughtsColors.of(context).text,
      ),
      onClose: () => _show(_Stage.counting),
      onFinish: () => _finish(count),
    ),
    _Stage.addByHand => PracticeAddByHand(
      count: count,
      subtitle: context.l10n.refuge_add_subtitle,
      onAdd: _addByHand,
      onClose: _leaveAddByHand,
    ),
    _Stage.edit => buildEdit(count),
    _Stage.ending => RefugeEnding(
      count: count,
      onDone: close,
      onKeepCounting: () => _show(_Stage.counting),
    ),
  };
}
