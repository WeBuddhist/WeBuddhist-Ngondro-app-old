import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_ending.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/vajrasattva/domain/vajrasattva_text.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_moon.dart';

/// Before the mantra: how to picture Vajrasattva.
class VajrasattvaVisualisation extends StatelessWidget {
  const VajrasattvaVisualisation({
    super.key,
    required this.onBegin,
    required this.onLeave,
  });

  final VoidCallback onBegin;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => _RecitationPage(
    title: context.l10n.vajrasattva_title,
    leaves: true,
    button: context.l10n.vajrasattva_begin_mantra,
    onNext: onBegin,
    onBack: onLeave,
    card: _TextCard(
      moonSize: _moonSize(context, 0.28),
      showsMantra: true,
      tibetan: vajrasattvaVisualisation.join('\n'),
      english: vajrasattvaVisualisationMeaning,
    ),
  );
}

/// After the mantra: the confession.
class VajrasattvaConfession extends StatelessWidget {
  const VajrasattvaConfession({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _RecitationPage(
    title: context.l10n.vajrasattva_confess,
    button: context.l10n.four_thoughts_practice_continue,
    onNext: onNext,
    onBack: onBack,
    card: _TextCard(
      moonSize: _moonSize(context, 0.13),
      tibetan:
          '${vajrasattvaConfession.join('\n')}\n$vajrasattvaConfessionPrayer',
      english:
          '$vajrasattvaConfessionMeaning\n\n'
          '$vajrasattvaConfessionPrayerMeaning',
    ),
  );
}

/// Vajrasattva's answer, and the short mantra, which isn't counted.
class VajrasattvaPurified extends StatelessWidget {
  const VajrasattvaPurified({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final small = TextStyle(
      fontSize: 15,
      color: colors.onSurface.withValues(alpha: 0.7),
    );
    return _RecitationPage(
      title: context.l10n.vajrasattva_purified,
      button: context.l10n.four_thoughts_practice_continue,
      onNext: onNext,
      onBack: onBack,
      card: _TextCard(
        moonSize: _moonSize(context, 0.21),
        tibetan: vajrasattvaAnswer,
        // On one line.
        tibetanSize: 16,
        english: vajrasattvaAnswerMeaning,
      ),
      below: PracticeCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              context.l10n.vajrasattva_recite_short,
              textAlign: TextAlign.center,
              style: small,
            ),
            const SizedBox(height: 8),
            const PracticeTibetan(vajrasattvaShortMantra, size: 30),
            Text(
              vajrasattvaShortMantraPronunciation,
              textAlign: TextAlign.center,
              style: small,
            ),
          ],
        ),
      ),
    );
  }
}

/// The end of a session: the dedication, today's mantras and how far they have
/// come. They are kept already, whichever way people leave.
class VajrasattvaEnding extends StatelessWidget {
  const VajrasattvaEnding({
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
    hasLanguages: true,
    dedication: Column(
      spacing: 10,
      children: [
        const FourThoughtsHands(width: 60),
        PracticeTwoTexts(
          tibetan: vajrasattvaDedication.join('\n'),
          other: vajrasattvaDedicationMeaning,
          color: AppColors.surfaceWhite,
        ),
      ],
    ),
  );
}

double _moonSize(BuildContext context, double share) =>
    MediaQuery.sizeOf(context).height * share;

class _RecitationPage extends StatelessWidget {
  const _RecitationPage({
    required this.title,
    required this.button,
    required this.onNext,
    required this.onBack,
    required this.card,
    this.below,
    this.leaves = false,
  });

  final String title;
  final String button;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final Widget card;
  final Widget? below;

  /// Closes the practice, where the others go back a page.
  final bool leaves;

  @override
  Widget build(BuildContext context) => PracticePage(
    title: title,
    hasLanguages: true,
    wayOut: leaves ? PracticeWayOut.leave : PracticeWayOut.back,
    onOut: onBack,
    footer: FourThoughtsButton.card(label: button, onPressed: onNext),
    child: Column(
      spacing: 12,
      children: [card, if (below case final below?) below],
    ),
  );
}

/// The moon on maroon, and the text below it.
class _TextCard extends StatelessWidget {
  const _TextCard({
    required this.moonSize,
    required this.tibetan,
    required this.english,
    this.showsMantra = false,
    this.tibetanSize = 19,
  });

  final double moonSize;
  final bool showsMantra;
  final String tibetan;
  final String english;
  final double tibetanSize;

  @override
  Widget build(BuildContext context) => PracticeCard(
    child: Column(
      children: [
        Container(
          width: double.infinity,
          color: fourThoughtsMaroon,
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          child: VajrasattvaMoon(size: moonSize, showsMantra: showsMantra),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: PracticeTwoTexts(
            tibetan: tibetan,
            tibetanSize: tibetanSize,
            other: english,
          ),
        ),
      ],
    ),
  );
}
