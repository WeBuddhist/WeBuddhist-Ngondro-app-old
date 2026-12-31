import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/bodhicitta/domain/bodhicitta_text.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_practice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_counting_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_picture.dart';

/// The verse, and below it a large place to tap after each one. The screen
/// stays on: a verse takes a while.
class BodhicittaCounting extends StatefulWidget {
  const BodhicittaCounting({
    super.key,
    required this.count,
    required this.onVerse,
    required this.onUndo,
    required this.onAddByHand,
    required this.onHandsFree,
    required this.onFinish,
    required this.onLeave,
  });

  final PracticeCount count;
  final VoidCallback onVerse;
  final VoidCallback onUndo;
  final VoidCallback onAddByHand;
  final VoidCallback onHandsFree;
  final VoidCallback onFinish;
  final VoidCallback onLeave;

  @override
  State<BodhicittaCounting> createState() => _BodhicittaCountingState();
}

class _BodhicittaCountingState extends State<BodhicittaCounting> {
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
      title: l10n.bodhicitta_short_title,
      count: widget.count,
      hint: l10n.bodhicitta_tap_after,
      countLabel: l10n.bodhicitta_count_one(
        practiceNumber(context, widget.count.today),
      ),
      onCount: widget.onVerse,
      onUndo: widget.onUndo,
      onAddByHand: widget.onAddByHand,
      onFinish: widget.onFinish,
      onLeave: widget.onLeave,
      cards: [
        PracticeCard(
          padding: const EdgeInsets.all(16),
          child: PracticeTwoTexts(
            tibetan: bodhicittaVerse.join('\n'),
            other: bodhicittaVerseMeaning,
          ),
        ),
        PracticeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: PracticeMala(
            widget.count,
            size: 60,
            picture: (_) => const RefugePicture(asset: Brand.fourThoughtsImage),
            trailing: HandsFreeButton(onPressed: widget.onHandsFree),
          ),
        ),
      ],
    );
  }
}
