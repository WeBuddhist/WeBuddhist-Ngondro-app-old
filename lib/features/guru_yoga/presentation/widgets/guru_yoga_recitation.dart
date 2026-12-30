import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/guru_yoga/domain/guru_yoga_text.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_lights.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_picture.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';

/// What comes before the mantra, a page for each part, in the order of the
/// text.
enum GuruYogaPart { see, invite, offer, receive }

class GuruYogaRecitation extends StatelessWidget {
  const GuruYogaRecitation({
    super.key,
    required this.part,
    required this.onNext,
    required this.onMantra,
    required this.onBack,
  });

  final GuruYogaPart part;

  /// To the next part, or to the mantra after the last.
  final VoidCallback onNext;

  /// Past the other parts, from the first.
  final VoidCallback onMantra;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isFirst = part == GuruYogaPart.see;
    return PracticePage(
      title: l10n.guru_yoga_title,
      hasLanguages: true,
      fills: true,
      wayOut: isFirst ? PracticeWayOut.leave : PracticeWayOut.back,
      onOut: onBack,
      footer:
          isFirst
              ? PracticeButtons(
                quietLabel: l10n.guru_yoga_to_mantra,
                onQuiet: onMantra,
                label: l10n.guru_yoga_next,
                onPressed: onNext,
              )
              : FourThoughtsButton.card(
                label:
                    part == GuruYogaPart.receive
                        ? l10n.guru_yoga_recite_mantra
                        : l10n.guru_yoga_next,
                onPressed: onNext,
              ),
      child: switch (part) {
        GuruYogaPart.see => _PartCard(
          part: part,
          title: l10n.guru_yoga_see,
          hint: l10n.guru_yoga_see_hint,
          hasPicture: true,
          child: PracticeTwoTexts(
            tibetan: guruYogaVisualisation.join('\n'),
            other: guruYogaVisualisationMeaning,
            tibetanSize: 19,
            otherSize: 14,
          ),
        ),
        GuruYogaPart.invite => _PartCard(
          part: part,
          title: l10n.guru_yoga_invite,
          hint: l10n.guru_yoga_invite_hint,
          hasPicture: true,
          child: Column(
            spacing: 4,
            children: [
              PracticeTwoTexts(
                tibetan: guruYogaInvitation.join('\n'),
                other: guruYogaInvitationMeaning,
                tibetanSize: 23,
              ),
              PracticeTwoTexts(
                tibetan: guruYogaInvitationMantra,
                other: guruYogaInvitationMantraPronunciation,
                tibetanSize: 23,
                color: practiceAccent(context, gold: true),
              ),
            ],
          ),
        ),
        GuruYogaPart.offer => Column(
          spacing: 12,
          children: [
            Expanded(
              child: _PartCard(
                part: part,
                title: l10n.guru_yoga_offer,
                hint: l10n.guru_yoga_offer_hint,
                child: PracticeTwoTexts(
                  tibetan: guruYogaBranches.join('\n'),
                  other: guruYogaBranchesMeaning,
                  otherSize: 14,
                ),
              ),
            ),
            Expanded(
              child: _PartCard(
                title: l10n.guru_yoga_pray,
                hint: l10n.guru_yoga_pray_hint,
                child: PracticeTwoTexts(
                  tibetan: guruYogaPrayer.join('\n'),
                  other: guruYogaPrayerMeaning,
                  otherSize: 14,
                ),
              ),
            ),
          ],
        ),
        GuruYogaPart.receive => _PartCard(
          part: part,
          title: l10n.guru_yoga_receive,
          hint: l10n.guru_yoga_receive_hint,
          above: const GuruYogaLights(),
          child: PracticeTwoTexts(
            tibetan: guruYogaEmpowerments.join('\n'),
            other: guruYogaEmpowermentsMeaning,
            tibetanSize: 22,
          ),
        ),
      },
    );
  }
}

/// A part's name, what to do, and its words in the middle of what is left.
class _PartCard extends StatelessWidget {
  const _PartCard({
    this.part,
    required this.title,
    required this.hint,
    this.hasPicture = false,
    this.above,
    required this.child,
  });

  /// Which of the pages it is, said at the top right.
  final GuruYogaPart? part;
  final String title;
  final String hint;
  final bool hasPicture;

  /// Between the hint and the words.
  final Widget? above;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = Theme.of(context).colorScheme.onSurface;
    final soft = ink.withValues(alpha: 0.7);
    return PracticeCard(
      child: Column(
        children: [
          if (hasPicture)
            Semantics(
              image: true,
              label: l10n.guru_yoga_picture,
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.sizeOf(context).height * 0.23,
                child: const GuruYogaPicture(zoom: 2.12),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                      if (part case final part?)
                        Text(
                          l10n.refuge_total(
                            practiceNumber(context, part.index + 1),
                            practiceNumber(context, GuruYogaPart.values.length),
                          ),
                          style: TextStyle(fontSize: 13, color: soft),
                        ),
                    ],
                  ),
                  Text(hint, style: TextStyle(fontSize: 14, color: soft)),
                  if (above case final above?)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: above,
                    ),
                  const SizedBox(height: 8),
                  Expanded(child: Center(child: child)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
