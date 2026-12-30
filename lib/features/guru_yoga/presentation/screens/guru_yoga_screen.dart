import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/guru_yoga/domain/guru_yoga_text.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/providers/guru_yoga_providers.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_counting.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_picture.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_recitation.dart';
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

enum _Stage { reciting, counting, handsFree, addByHand, edit, ending }

/// Guru yoga, in the order of the text: see the master, invite him, offer and
/// pray, receive the empowerments, recite the mantra, and dedicate. The first
/// time, it asks where to begin.
class GuruYogaScreen extends ConsumerStatefulWidget {
  const GuruYogaScreen({super.key, this.entry = PracticeEntry.practice});

  /// Opened from Home at a page of its own, it closes after that.
  final PracticeEntry entry;

  @override
  ConsumerState<GuruYogaScreen> createState() => _GuruYogaScreenState();
}

class _GuruYogaScreenState extends ConsumerState<GuruYogaScreen>
    with PracticeCounting {
  late _Stage _stage = switch (widget.entry) {
    PracticeEntry.practice => _Stage.reciting,
    PracticeEntry.addByHand => _Stage.addByHand,
    PracticeEntry.edit => _Stage.edit,
  };

  GuruYogaPart _part = GuruYogaPart.see;

  @override
  PracticeCountProvider get countProvider => guruYogaCountProvider;

  void _show(_Stage stage) => setState(() => _stage = stage);

  void _start(int soFar, int goal) {
    counter.start(soFar: soFar, goal: goal);
    _show(_Stage.reciting);
  }

  void _nextPart() =>
      _part == GuruYogaPart.values.last
          ? _show(_Stage.counting)
          : setState(() => _part = GuruYogaPart.values[_part.index + 1]);

  void _addByHand(int mantras) {
    addByHand(mantras);
    _leaveAddByHand();
  }

  void _leaveAddByHand() =>
      widget.entry == PracticeEntry.addByHand
          ? close()
          : _show(_Stage.counting);

  void _finish(PracticeCount count) =>
      count.today > 0 ? _show(_Stage.ending) : close();

  /// Where back leads; null closes the practice.
  VoidCallback? get _back => switch (_stage) {
    _Stage.reciting when _part != GuruYogaPart.see =>
      () => setState(() => _part = GuruYogaPart.values[_part.index - 1]),
    _Stage.reciting || _Stage.counting || _Stage.edit => null,
    _Stage.addByHand when widget.entry == PracticeEntry.addByHand => null,
    _Stage.addByHand ||
    _Stage.handsFree ||
    _Stage.ending => () => _show(_Stage.counting),
  };

  @override
  Widget build(BuildContext context) {
    final count = watchCount();
    final isStarted = count != null && count.isStarted;
    final back = isStarted ? _back : null;

    return PopScope(
      canPop: back == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back?.call();
      },
      child: Scaffold(
        body:
            count == null
                ? const SizedBox.expand()
                : isStarted
                ? _buildStage(count)
                : PracticeSetup(
                  title: context.l10n.guru_yoga_title,
                  soFarLabel: context.l10n.guru_yoga_so_far,
                  startLabel: context.l10n.hands_free_start,
                  onStart: _start,
                  onClose: close,
                ),
      ),
    );
  }

  Widget _buildStage(PracticeCount count) {
    final l10n = context.l10n;
    return switch (_stage) {
      _Stage.reciting => GuruYogaRecitation(
        // So that each starts at the top.
        key: ValueKey(_part),
        part: _part,
        onNext: _nextPart,
        onMantra: () => _show(_Stage.counting),
        onBack: _back ?? close,
      ),
      _Stage.counting => GuruYogaCounting(
        count: count,
        onCount: countOne,
        onUndo: counter.undo,
        onAddByHand: () => _show(_Stage.addByHand),
        onHandsFree: () => _show(_Stage.handsFree),
        onFinish: () => _finish(count),
        onLeave: close,
      ),
      _Stage.handsFree => HandsFreePractice(
        title: l10n.guru_yoga_title,
        count: count,
        counter: counter,
        settings: guruYogaHandsFreeProvider,
        words: HandsFreeWords(
          intro: l10n.guru_yoga_hands_free_intro,
          recite: l10n.guru_yoga_hands_free_pace,
          reciteHint: l10n.guru_yoga_hands_free_pace_hint,
          soundHint: l10n.guru_yoga_hands_free_sound_hint,
          voiceHint: l10n.guru_yoga_hands_free_voice_hint,
          reciting: l10n.hands_free_recite,
          roundsTitle: l10n.guru_yoga_mantras,
          fewerRounds: l10n.guru_yoga_fewer_mantras,
          moreRounds: l10n.guru_yoga_more_mantras,
          roundsDone: l10n.guru_yoga_mantras_done,
          pausedHint: l10n.guru_yoga_paused_hint,
        ),
        picture: (_) => const ClipOval(child: GuruYogaPicture()),
        text: const GuruYogaMantra(),
        voice: guruYogaVoice,
        onClose: () => _show(_Stage.counting),
        onFinish: () => _finish(count),
      ),
      _Stage.addByHand => PracticeAddByHand(
        count: count,
        subtitle: l10n.guru_yoga_add_subtitle,
        quickMalas: const [1, 5, 10],
        onAdd: _addByHand,
        onClose: _leaveAddByHand,
      ),
      _Stage.edit => buildEdit(count),
      _Stage.ending => PracticeEndingPage(
        count: count,
        hasLanguages: true,
        onGround: true,
        dedication: Column(
          spacing: 18,
          children: [
            const FourThoughtsHands(width: 72),
            PracticeTwoTexts(
              tibetan: guruYogaDedication.join('\n'),
              other: guruYogaDedicationMeaning,
              tibetanSize: 22,
              otherSize: 18,
            ),
          ],
        ),
        onDone: close,
        onKeepCounting: () => _show(_Stage.counting),
      ),
    };
  }
}
