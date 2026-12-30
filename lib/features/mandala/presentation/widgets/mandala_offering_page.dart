import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_plate.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_verse.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';

/// Before counting: where each heap goes on the plate, and the verse.
class MandalaOfferingPage extends StatelessWidget {
  const MandalaOfferingPage({
    super.key,
    required this.onBegin,
    required this.onLeave,
  });

  final VoidCallback onBegin;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = Theme.of(context).colorScheme.onSurface;
    final plateSize = (MediaQuery.sizeOf(context).height * 0.31).clamp(
      150.0,
      276.0,
    );
    return PracticePage(
      title: l10n.mandala_short_title,
      hasLanguages: true,
      wayOut: PracticeWayOut.leave,
      onOut: onLeave,
      footer: FourThoughtsButton.card(
        label: l10n.mandala_begin,
        onPressed: onBegin,
      ),
      child: PracticeCard(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: fourThoughtsMaroon,
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              child: Semantics(
                image: true,
                label: l10n.mandala_plate,
                child: SizedBox.square(
                  dimension: plateSize,
                  child: const MandalaPlate(isNumbered: true),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                children: [
                  Text(
                    l10n.mandala_heaps,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: ink.withValues(alpha: 0.7),
                    ),
                  ),
                  Divider(height: 25, color: ink.withValues(alpha: 0.1)),
                  MandalaVerse(
                    mantraColor: practiceAccent(context, gold: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
