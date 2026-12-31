import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/bodhicitta/domain/bodhicitta_text.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_picture.dart';

/// Before the verse: the four immeasurables.
class BodhicittaImmeasurables extends StatelessWidget {
  const BodhicittaImmeasurables({
    super.key,
    required this.onBegin,
    required this.onLeave,
  });

  final VoidCallback onBegin;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => _RecitationPage(
    title: context.l10n.bodhicitta_immeasurables,
    wayOut: PracticeWayOut.leave,
    onOut: onLeave,
    button: context.l10n.bodhicitta_begin,
    onNext: onBegin,
    tibetan: bodhicittaImmeasurables.join('\n'),
    english: bodhicittaImmeasurablesMeaning,
  );
}

/// After the verse: the bodhicitta of the mantra path, which isn't counted.
class BodhicittaClosing extends StatelessWidget {
  const BodhicittaClosing({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _RecitationPage(
    title: context.l10n.bodhicitta_short_title,
    wayOut: PracticeWayOut.back,
    onOut: onBack,
    button: context.l10n.four_thoughts_practice_continue,
    onNext: onNext,
    tibetan: bodhicittaClosing.join('\n'),
    english: bodhicittaClosingMeaning,
  );
}

/// The painting, as wide as the card, and the text below it.
class _RecitationPage extends StatelessWidget {
  const _RecitationPage({
    required this.title,
    required this.wayOut,
    required this.onOut,
    required this.button,
    required this.onNext,
    required this.tibetan,
    required this.english,
  });

  final String title;
  final PracticeWayOut wayOut;
  final VoidCallback onOut;
  final String button;
  final VoidCallback onNext;
  final String tibetan;
  final String english;

  @override
  Widget build(BuildContext context) => PracticePage(
    title: title,
    hasLanguages: true,
    wayOut: wayOut,
    onOut: onOut,
    footer: FourThoughtsButton.card(label: button, onPressed: onNext),
    child: PracticeCard(
      child: Column(
        children: [
          if (Brand.fourThoughtsImage.isNotEmpty)
            SizedBox(
              height: (MediaQuery.sizeOf(context).height * 0.2).clamp(90, 180),
              width: double.infinity,
              child: const RefugePicture(asset: Brand.fourThoughtsImage),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: PracticeTwoTexts(tibetan: tibetan, other: english),
          ),
        ],
      ),
    ),
  );
}
