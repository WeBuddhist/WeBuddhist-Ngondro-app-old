import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/mandala/presentation/providers/mandala_providers.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_counting.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_offering_page.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_plate.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_verse.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_practice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_setup.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_counting.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_ending.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _Stage { offering, counting, handsFree, addByHand, edit, ending }

/// The mandala offering: see where the heaps go, offer with a tap after each
/// one or hands-free, and dedicate. The first time, it asks where to begin.
class MandalaScreen extends ConsumerStatefulWidget {
  const MandalaScreen({super.key, this.entry = PracticeEntry.practice});

  /// Opened from Home at a page of its own, it closes after that.
  final PracticeEntry entry;

  @override
  ConsumerState<MandalaScreen> createState() => _MandalaScreenState();
}

class _MandalaScreenState extends ConsumerState<MandalaScreen>
    with PracticeCounting {
  late _Stage _stage = switch (widget.entry) {
    PracticeEntry.practice => _Stage.offering,
    PracticeEntry.addByHand => _Stage.addByHand,
    PracticeEntry.edit => _Stage.edit,
  };

  @override
  PracticeCountProvider get countProvider => mandalaCountProvider;

  void _show(_Stage stage) => setState(() => _stage = stage);

  void _start(int soFar, int goal) {
    counter.start(soFar: soFar, goal: goal);
    _show(_Stage.offering);
  }

  void _addByHand(int offerings) {
    addByHand(offerings);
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
        switch (_stage) {
          _Stage.offering || _Stage.counting || _Stage.edit => true,
          _Stage.addByHand => widget.entry == PracticeEntry.addByHand,
          _Stage.handsFree || _Stage.ending => false,
        };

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
                  title: context.l10n.mandala_title,
                  soFarLabel: context.l10n.refuge_so_far,
                  startLabel: context.l10n.hands_free_start,
                  onStart: _start,
                  onClose: close,
                ),
      ),
    );
  }

  Widget _buildStage(PracticeCount count) => switch (_stage) {
    _Stage.offering => MandalaOfferingPage(
      onBegin: () => _show(_Stage.counting),
      onLeave: close,
    ),
    _Stage.counting => MandalaCounting(
      count: count,
      onOffering: countOne,
      onUndo: counter.undo,
      onAddByHand: () => _show(_Stage.addByHand),
      onHandsFree: () => _show(_Stage.handsFree),
      onFinish: () => _finish(count),
      onLeave: close,
    ),
    _Stage.handsFree => HandsFreePractice(
      title: context.l10n.mandala_short_title,
      count: count,
      counter: counter,
      settings: mandalaHandsFreeProvider,
      words: HandsFreeWords(
        intro: context.l10n.mandala_hands_free_intro,
        recite: context.l10n.mandala_hands_free_offer,
        reciteHint: context.l10n.mandala_hands_free_offer_hint,
        act: context.l10n.mandala_hands_free_clear,
        actHint: context.l10n.mandala_hands_free_clear_hint,
        actNow: context.l10n.mandala_hands_free_clear_now,
        soundHint: context.l10n.mandala_hands_free_sound_hint,
      ),
      picture: MandalaPlate.live,
      text: const MandalaVerse(
        tibetanSize: 17,
        englishSize: 14,
        color: AppColors.surfaceWhite,
        mantraColor: fourThoughtsGold,
      ),
      onClose: () => _show(_Stage.counting),
      onFinish: () => _finish(count),
    ),
    _Stage.addByHand => PracticeAddByHand(
      count: count,
      subtitle: context.l10n.mandala_add_subtitle,
      onAdd: _addByHand,
      onClose: _leaveAddByHand,
    ),
    _Stage.edit => buildEdit(count),
    _Stage.ending => PracticeEndingPage(
      count: count,
      dedication: const PracticeDedication(),
      onDone: close,
      onKeepCounting: () => _show(_Stage.counting),
    ),
  };
}
