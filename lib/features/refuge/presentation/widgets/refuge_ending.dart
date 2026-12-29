import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_ending.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';

/// The end of a session: the dedication, today's rounds and how far they have
/// come. The rounds are kept already, whichever way people leave.
class RefugeEnding extends StatelessWidget {
  const RefugeEnding({
    super.key,
    required this.count,
    required this.onDone,
    required this.onKeepCounting,
  });

  final PracticeCount count;
  final VoidCallback onDone;
  final VoidCallback onKeepCounting;

  @override
  Widget build(BuildContext context) => PracticeEndingPage(
    count: count,
    onDone: onDone,
    onKeepCounting: onKeepCounting,
    dedication: const Padding(
      padding: EdgeInsets.only(top: 14, bottom: 24),
      child: Column(
        spacing: 24,
        children: [
          FourThoughtsHands(width: 96),
          PracticeEnglish(
            fourThoughtsDedication,
            size: 22,
            color: AppColors.surfaceWhite,
          ),
        ],
      ),
    ),
  );
}
