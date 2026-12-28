import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_count.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_numbers.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_section.dart';

/// The end of a session: the dedication, today's rounds and how far they have
/// come. The rounds are kept already, whichever way people leave.
class RefugeEnding extends StatelessWidget {
  const RefugeEnding({
    super.key,
    required this.count,
    required this.onDone,
    required this.onKeepCounting,
  });

  final RefugeCount count;
  final VoidCallback onDone;
  final VoidCallback onKeepCounting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const small = TextStyle(fontSize: 14, color: fourThoughtsSecondaryText);

    return FourThoughtsPage(
      color: fourThoughtsMaroon,
      trailing: const SizedBox.shrink(),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FourThoughtsButton(
            label: l10n.four_thoughts_dedicate_finish,
            onPressed: onDone,
          ),
          TextButton(
            onPressed: onKeepCounting,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.surfaceWhite,
              minimumSize: const Size(0, 48),
            ),
            child: Text(
              l10n.refuge_keep_counting,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: FourThoughtsHands(width: 104)),
          const SizedBox(height: 28),
          Text(
            fourThoughtsDedication,
            locale: const Locale('en'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFontConfig.getFontFamily('en', FontType.content),
              fontSize: 24,
              height: 1.3,
              color: AppColors.surfaceWhite,
            ),
          ),
          const SizedBox(height: 40),
          const Divider(height: 1, color: fourThoughtsTrack),
          const SizedBox(height: 20),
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
                      refugeNumber(context, count.today),
                      style: fourThoughtsTitleStyle(context, size: 60),
                    ),
                  ),
                ),
                Text(
                  l10n.refuge_today_label,
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.surfaceWhite,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          RefugeBar(
            progress: count.progress,
            color: fourThoughtsGold,
            trackColor: fourThoughtsTrack,
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                l10n.refuge_total(
                  refugeNumber(context, count.total),
                  refugeNumber(context, count.goal),
                ),
                style: small,
              ),
              Text(
                count.left > 0
                    ? l10n.refuge_to_go(refugeNumber(context, count.left))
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
