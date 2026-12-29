import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_counting.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/providers/vajrasattva_count_provider.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_counting.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_recitation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _Stage {
  visualisation,
  counting,
  largeText,
  addByHand,
  edit,
  confession,
  purified,
  ending,
}

/// Vajrasattva, in the order of the text: picture him, recite the long mantra
/// with a tap for each, confess, and dedicate. The first time, it asks where to
/// begin.
class VajrasattvaScreen extends ConsumerStatefulWidget {
  const VajrasattvaScreen({super.key, this.entry = PracticeEntry.practice});

  /// Opened from Home at a page of its own, it closes after that.
  final PracticeEntry entry;

  @override
  ConsumerState<VajrasattvaScreen> createState() => _VajrasattvaScreenState();
}

class _VajrasattvaScreenState extends ConsumerState<VajrasattvaScreen>
    with PracticeCounting {
  late _Stage _stage = switch (widget.entry) {
    PracticeEntry.practice => _Stage.visualisation,
    PracticeEntry.addByHand => _Stage.addByHand,
    PracticeEntry.edit => _Stage.edit,
  };

  @override
  PracticeCountProvider get countProvider => vajrasattvaCountProvider;

  void _show(_Stage stage) => setState(() => _stage = stage);

  void _start(int soFar, int goal) {
    counter.start(soFar: soFar, goal: goal);
    _show(_Stage.visualisation);
  }

  void _addByHand(int mantras) {
    addByHand(mantras);
    _leaveAddByHand();
  }

  void _leaveAddByHand() =>
      widget.entry == PracticeEntry.addByHand
          ? close()
          : _show(_Stage.counting);

  void _finish(PracticeCount count) =>
      count.today > 0 ? _show(_Stage.confession) : close();

  /// Where back leads; null closes the practice.
  _Stage? get _previous => switch (_stage) {
    _Stage.visualisation || _Stage.counting || _Stage.edit => null,
    _Stage.addByHand when widget.entry == PracticeEntry.addByHand => null,
    _Stage.purified => _Stage.confession,
    _Stage.largeText ||
    _Stage.addByHand ||
    _Stage.confession ||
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
                  title: context.l10n.vajrasattva_title,
                  soFarLabel: context.l10n.vajrasattva_so_far,
                  startLabel: context.l10n.four_thoughts_time_begin,
                  onStart: _start,
                  onClose: close,
                ),
      ),
    );
  }

  Widget _buildStage(PracticeCount count) => switch (_stage) {
    _Stage.visualisation => VajrasattvaVisualisation(
      onBegin: () => _show(_Stage.counting),
      onLeave: close,
    ),
    _Stage.counting || _Stage.largeText => VajrasattvaCounting(
      count: count,
      textIsLarge: _stage == _Stage.largeText,
      onTextLarge: (large) => _show(large ? _Stage.largeText : _Stage.counting),
      onMantra: countOne,
      onUndo: counter.undo,
      onAddByHand: () => _show(_Stage.addByHand),
      onFinish: () => _finish(count),
      onLeave: close,
    ),
    _Stage.addByHand => PracticeAddByHand(
      count: count,
      subtitle: context.l10n.vajrasattva_add_subtitle,
      onAdd: _addByHand,
      onClose: _leaveAddByHand,
    ),
    _Stage.confession => VajrasattvaConfession(
      onNext: () => _show(_Stage.purified),
      onBack: () => _show(_Stage.counting),
    ),
    _Stage.purified => VajrasattvaPurified(
      onNext: () => _show(_Stage.ending),
      onBack: () => _show(_Stage.confession),
    ),
    _Stage.edit => buildEdit(count),
    _Stage.ending => VajrasattvaEnding(
      count: count,
      onDone: close,
      onKeepCounting: () => _show(_Stage.counting),
    ),
  };
}
