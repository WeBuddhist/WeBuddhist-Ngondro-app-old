import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/practice_language_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Tibetan, or its meaning or pronunciation, by the language chosen at the
/// top of the page. As high as the longer of the
/// two, so that nothing moves from one to the other.
class PracticeTwoTexts extends ConsumerWidget {
  const PracticeTwoTexts({
    super.key,
    required this.tibetan,
    required this.other,
    this.tibetanSize = 19,
    this.otherSize = 16,
    this.color,
  });

  final String tibetan;
  final String other;
  final double tibetanSize;
  final double otherSize;

  /// The theme's, when null.
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IndexedStack(
    alignment: Alignment.center,
    index: ref.watch(practiceInEnglishProvider) ? 1 : 0,
    children: [
      PracticeTibetan(tibetan, size: tibetanSize, color: color),
      PracticeEnglish(other, size: otherSize, color: color),
    ],
  );
}

class PracticeTibetan extends StatelessWidget {
  const PracticeTibetan(this.text, {super.key, required this.size, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    withTibetanLineBreakOpportunities(text),
    locale: const Locale('bo'),
    textAlign: TextAlign.center,
    style: fourThoughtsTibetanStyle.copyWith(
      fontSize: size,
      height: 1.6,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    ),
  );
}

/// English, or words written in its letters.
class PracticeEnglish extends StatelessWidget {
  const PracticeEnglish(this.text, {super.key, required this.size, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    locale: const Locale('en'),
    textAlign: TextAlign.center,
    style: TextStyle(
      fontFamily: AppFontConfig.getFontFamily('en', FontType.content),
      fontSize: size,
      height: 1.45,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    ),
  );
}
