import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_plate.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_verse.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_practice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_counting_page.dart';

/// The verse, and below it a large place to tap after each offering. The screen
/// stays on: an offering takes a while.
class MandalaCounting extends StatefulWidget {
  const MandalaCounting({
    super.key,
    required this.count,
    required this.onOffering,
    required this.onUndo,
    required this.onAddByHand,
    required this.onHandsFree,
    required this.onFinish,
    required this.onLeave,
  });

  final PracticeCount count;
  final VoidCallback onOffering;
  final VoidCallback onUndo;
  final VoidCallback onAddByHand;
  final VoidCallback onHandsFree;
  final VoidCallback onFinish;
  final VoidCallback onLeave;

  @override
  State<MandalaCounting> createState() => _MandalaCountingState();
}

class _MandalaCountingState extends State<MandalaCounting> {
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
    return PracticeCountingPage(
      title: l10n.mandala_short_title,
      count: widget.count,
      hint: l10n.mandala_tap_after,
      countLabel: l10n.mandala_count_one(
        practiceNumber(context, widget.count.today),
      ),
      onCount: widget.onOffering,
      onUndo: widget.onUndo,
      onAddByHand: widget.onAddByHand,
      onFinish: widget.onFinish,
      onLeave: widget.onLeave,
      cards: [
        PracticeCard(
          padding: const EdgeInsets.all(14),
          child: MandalaVerse(mantraColor: practiceAccent(context, gold: true)),
        ),
        PracticeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: PracticeMala(
            widget.count,
            size: 60,
            picture: (_) => const MandalaPlate(),
            trailing: HandsFreeButton(onPressed: widget.onHandsFree),
          ),
        ),
      ],
    );
  }
}
