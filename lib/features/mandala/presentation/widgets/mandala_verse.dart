import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/practice_language_provider.dart';
import 'package:flutter_pecha/features/mandala/domain/mandala_text.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The verse and, in [mantraColor], the mantra, in the language chosen at the
/// top of the page. As high as the longer of the two languages, so that nothing
/// moves from one to the other.
class MandalaVerse extends ConsumerWidget {
  const MandalaVerse({
    super.key,
    this.tibetanSize = 18,
    this.englishSize = 15,
    this.color,
    required this.mantraColor,
  });

  final double tibetanSize;
  final double englishSize;

  /// The theme's, when null.
  final Color? color;
  final Color mantraColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IndexedStack(
    alignment: Alignment.center,
    index: ref.watch(practiceInEnglishProvider) ? 1 : 0,
    children: [
      Column(
        children: [
          PracticeTibetan(
            mandalaVerse.join('\n'),
            size: tibetanSize,
            color: color,
          ),
          PracticeTibetan(mandalaMantra, size: tibetanSize, color: mantraColor),
        ],
      ),
      Column(
        spacing: 6,
        children: [
          PracticeEnglish(mandalaVerseMeaning, size: englishSize, color: color),
          PracticeEnglish(
            mandalaMantraPronunciation,
            size: englishSize,
            color: mantraColor,
          ),
        ],
      ),
    ],
  );
}
