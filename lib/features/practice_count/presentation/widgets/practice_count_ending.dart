import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_section.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_reached.dart';

/// At the end of a session: what was done today, and how far it has come.
class PracticeCountSummary extends StatelessWidget {
  const PracticeCountSummary(this.count, {super.key});

  final PracticeCount count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final small = TextStyle(
      fontSize: 14,
      color: colors.onSurface.withValues(alpha: 0.7),
    );
    return PracticeCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 10,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      practiceNumber(context, count.today),
                      style: fourThoughtsTitleStyle(
                        context,
                        size: 48,
                        color: practiceAccent(context),
                      ),
                    ),
                  ),
                ),
                Text(
                  l10n.refuge_today_label,
                  style: TextStyle(fontSize: 17, color: colors.onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          PracticeBar(
            progress: count.progress,
            color: practiceProgressColor(context),
            trackColor: practiceProgressColor(context).withValues(alpha: 0.18),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                l10n.refuge_total(
                  practiceNumber(context, count.total),
                  practiceNumber(context, count.goal),
                ),
                style: small,
              ),
              Text(
                count.left > 0
                    ? l10n.refuge_to_go(practiceNumber(context, count.left))
                    : l10n.refuge_complete,
                style: small,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The dedication for a practice that has none in its own text. On maroon.
class PracticeDedication extends StatelessWidget {
  const PracticeDedication({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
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
  );
}

/// The end of a session: [dedication], and below it the numbers. They are kept
/// already, whichever way people leave.
class PracticeEndingPage extends StatelessWidget {
  const PracticeEndingPage({
    super.key,
    required this.dedication,
    this.onGround = false,
    this.hasLanguages = false,
    required this.count,
    required this.onDone,
    required this.onKeepCounting,
  });

  /// On maroon, unless it is [onGround].
  final Widget dedication;

  /// [dedication] straight on the app's own ground, and the buttons below the
  /// numbers, not at the foot of the screen.
  final bool onGround;
  final bool hasLanguages;
  final PracticeCount count;
  final VoidCallback onDone;
  final VoidCallback onKeepCounting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final buttons = PracticeButtons(
      quietLabel: l10n.refuge_keep_counting,
      onQuiet: onKeepCounting,
      label: l10n.refuge_finish,
      onPressed: onDone,
    );
    return PracticePage(
      title: l10n.four_thoughts_dedicate,
      hasLanguages: hasLanguages,
      footer: onGround ? null : buttons,
      child: Column(
        spacing: 12,
        children: [
          if (onGround)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: dedication,
            )
          else
            PracticeCard(
              color: fourThoughtsMaroon,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              child: dedication,
            ),
          if (practicePathIsOn ? practicePathStepReachedToday(count) : null
              case final step?)
            PracticePathReached(step: step, isGoal: step == count.goal),
          PracticeCountSummary(count),
          if (onGround)
            Padding(padding: const EdgeInsets.only(top: 12), child: buttons),
        ],
      ),
    );
  }
}
