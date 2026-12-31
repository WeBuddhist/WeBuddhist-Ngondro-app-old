import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/bodhicitta/domain/bodhicitta_text.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/providers/bodhicitta_providers.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/widgets/bodhicitta_counting.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/widgets/bodhicitta_recitation.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_practice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_setup.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_counting.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_ending.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _Stage {
  immeasurables,
  counting,
  handsFree,
  addByHand,
  edit,
  closing,
  ending,
}

/// Cultivating bodhicitta, in the order of the text: the four immeasurables,
/// the verse with a tap for each, the closing verse, and the dedication. The
/// first time, it asks where to begin.
class BodhicittaScreen extends ConsumerStatefulWidget {
  const BodhicittaScreen({super.key, this.entry = PracticeEntry.practice});

  /// Opened from Home at a page of its own, it closes after that.
  final PracticeEntry entry;

  @override
  ConsumerState<BodhicittaScreen> createState() => _BodhicittaScreenState();
}

class _BodhicittaScreenState extends ConsumerState<BodhicittaScreen>
    with PracticeCounting {
  late _Stage _stage = switch (widget.entry) {
    PracticeEntry.practice => _Stage.immeasurables,
    PracticeEntry.addByHand => _Stage.addByHand,
    PracticeEntry.edit => _Stage.edit,
  };

  @override
  PracticeCountProvider get countProvider => bodhicittaCountProvider;

  void _show(_Stage stage) => setState(() => _stage = stage);

  void _start(int soFar, int goal) {
    counter.start(soFar: soFar, goal: goal);
    _show(_Stage.immeasurables);
  }

  void _addByHand(int verses) {
    addByHand(verses);
    _leaveAddByHand();
  }

  void _leaveAddByHand() =>
      widget.entry == PracticeEntry.addByHand
          ? close()
          : _show(_Stage.counting);

  void _finish(PracticeCount count) =>
      count.today > 0 ? _show(_Stage.closing) : close();

  /// Where back leads; null closes the practice.
  _Stage? get _previous => switch (_stage) {
    _Stage.immeasurables || _Stage.counting || _Stage.edit => null,
    _Stage.addByHand when widget.entry == PracticeEntry.addByHand => null,
    _Stage.handsFree ||
    _Stage.addByHand ||
    _Stage.closing ||
    _Stage.ending => _Stage.counting,
  };

  @override
  Widget build(BuildContext context) {
    final count = watchCount();
    final isStarted = count != null && count.isStarted;
    final previous = isStarted ? _previous : null;

    return PopScope(
      canPop: previous == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && previous != null) _show(previous);
      },
      child: Scaffold(
        body:
            count == null
                ? const SizedBox.expand()
                : isStarted
                ? _buildStage(count)
                : PracticeSetup(
                  title: context.l10n.bodhicitta_title,
                  soFarLabel: context.l10n.refuge_so_far,
                  startLabel: context.l10n.hands_free_start,
                  onStart: _start,
                  onClose: close,
                ),
      ),
    );
  }

  Widget _buildStage(PracticeCount count) => switch (_stage) {
    _Stage.immeasurables => BodhicittaImmeasurables(
      onBegin: () => _show(_Stage.counting),
      onLeave: close,
    ),
    _Stage.counting => BodhicittaCounting(
      count: count,
      onVerse: countOne,
      onUndo: counter.undo,
      onAddByHand: () => _show(_Stage.addByHand),
      onHandsFree: () => _show(_Stage.handsFree),
      onFinish: () => _finish(count),
      onLeave: close,
    ),
    _Stage.handsFree => HandsFreePractice(
      title: context.l10n.bodhicitta_short_title,
      count: count,
      counter: counter,
      words: HandsFreeWords(
        soundHint: context.l10n.bodhicitta_hands_free_sound_hint,
      ),
      settings: bodhicittaHandsFreeProvider,
      text: PracticeTwoTexts(
        tibetan: bodhicittaVerse.join('\n'),
        other: bodhicittaVerseMeaning,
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
    _Stage.closing => BodhicittaClosing(
      onNext: () => _show(_Stage.ending),
      onBack: () => _show(_Stage.counting),
    ),
    _Stage.ending => PracticeEndingPage(
      count: count,
      dedication: const PracticeDedication(),
      onDone: close,
      onKeepCounting: () => _show(_Stage.counting),
    ),
  };
}
