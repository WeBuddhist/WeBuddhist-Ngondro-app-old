import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_lamp.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

/// On the page with the dedication, on a day that brought them to [step].
class PracticePathReached extends StatelessWidget {
  const PracticePathReached({
    super.key,
    required this.step,
    required this.isGoal,
  });

  final int step;

  /// The last of them: the practice is done.
  final bool isGoal;

  static const _size = 58.0;

  @override
  Widget build(BuildContext context) {
    final tone = pathCream(context);
    final number = practiceNumber(context, step);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: tone.face,
        borderRadius: BorderRadius.circular(pathCardRadius),
      ),
      child: Row(
        spacing: 14,
        children: [
          const PracticePathLamp.lit(size: _size),
          Expanded(
            child: Text(
              isGoal
                  ? context.l10n.practice_path_completed(number)
                  : context.l10n.practice_path_reached(number),
              style: fourThoughtsTitleStyle(context, size: 19, color: tone.ink),
            ),
          ),
        ],
      ),
    );
  }
}
