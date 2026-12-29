import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_counting_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/vajrasattva/domain/vajrasattva_text.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_moon.dart';

/// The moon and the long mantra, in Tibetan or as it is pronounced, and a tap
/// after each one. The screen stays on: a mantra takes a while.
class VajrasattvaCounting extends StatefulWidget {
  const VajrasattvaCounting({
    super.key,
    required this.count,
    required this.textIsLarge,
    required this.onTextLarge,
    required this.onMantra,
    required this.onUndo,
    required this.onAddByHand,
    required this.onFinish,
    required this.onLeave,
  });

  final PracticeCount count;

  /// The mantra is large, on a card of its own; a tap anywhere on it counts too.
  final bool textIsLarge;
  final ValueChanged<bool> onTextLarge;
  final VoidCallback onMantra;
  final VoidCallback onUndo;
  final VoidCallback onAddByHand;
  final VoidCallback onFinish;
  final VoidCallback onLeave;

  @override
  State<VajrasattvaCounting> createState() => _VajrasattvaCountingState();
}

class _VajrasattvaCountingState extends State<VajrasattvaCounting> {
  bool _showPronunciation = false;

  @override
  void initState() {
    super.initState();
    ReelWakelock.hold(this);
  }

  @override
  void dispose() {
    ReelWakelock.release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final countLabel = l10n.vajrasattva_count_one(
      practiceNumber(context, widget.count.today),
    );
    if (widget.textIsLarge) {
      return PracticeTapAnywherePage(
        title: l10n.vajrasattva_title,
        count: widget.count,
        countLabel: countLabel,
        onCount: widget.onMantra,
        onClose: () => widget.onTextLarge(false),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child:
              _showPronunciation
                  ? const PracticeEnglish(
                    vajrasattvaMantraPronunciation,
                    size: 22,
                  )
                  : const PracticeTibetan(vajrasattvaMantra, size: 27),
        ),
      );
    }

    return PracticeCountingPage(
      title: l10n.vajrasattva_title,
      count: widget.count,
      hint: l10n.vajrasattva_tap_after,
      countLabel: countLabel,
      onCount: widget.onMantra,
      onUndo: widget.onUndo,
      onAddByHand: widget.onAddByHand,
      onFinish: widget.onFinish,
      onLeave: widget.onLeave,
      cards: [
        PracticeCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Column(
            children: [
              PracticeMala(
                widget.count,
                size: 84,
                picture: (size) => VajrasattvaMoon(size: size),
              ),
              Divider(
                height: 21,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.1),
              ),
              PracticeTwoTexts(
                showsSecond: _showPronunciation,
                tibetan: vajrasattvaMantra,
                other: vajrasattvaMantraPronunciation,
                otherSize: 15,
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  PracticeTextLink(
                    label:
                        _showPronunciation
                            ? l10n.four_thoughts_show_tibetan
                            : l10n.vajrasattva_show_pronunciation,
                    onTap:
                        () => setState(
                          () => _showPronunciation = !_showPronunciation,
                        ),
                  ),
                  PracticeTextLink(
                    label: l10n.vajrasattva_larger_text,
                    onTap: () => widget.onTextLarge(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
