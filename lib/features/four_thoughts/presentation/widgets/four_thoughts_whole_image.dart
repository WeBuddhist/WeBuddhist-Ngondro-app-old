import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_zoom.dart';
import 'package:flutter_pecha/features/mala/presentation/widgets/mantra_marquee.dart';

/// The image, and below it, in a place of its own, the verse moving along.
class FourThoughtsWholeImage extends StatelessWidget {
  const FourThoughtsWholeImage({
    super.key,
    required this.asset,
    required this.thought,
  });

  final String asset;
  final FourThought thought;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Expanded(
          child: Align(
            // A little up, away from the verse.
            alignment: const Alignment(0, -0.6),
            child: Semantics(
              image: true,
              label: context.l10n.four_thoughts_image_label,
              child: FourThoughtsZoom(asset: asset),
            ),
          ),
        ),
        // Held still it would show only the first words; the whole verse is
        // one tap away.
        if (!MediaQuery.disableAnimationsOf(context)) ...[
          const SizedBox(height: 8),
          // One line that keeps moving from right to left.
          MantraMarquee(
            text: thought.verse.join(' '),
            style: fourThoughtsTibetanStyle.copyWith(
              fontSize: 26,
              color: FourThoughtsColors.of(context).text,
            ),
            speedFactor: 0.65,
            gap: 96,
          ),
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.045),
        ],
      ],
    );
  }
}
