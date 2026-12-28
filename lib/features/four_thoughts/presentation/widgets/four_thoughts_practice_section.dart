import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Below the card on Home: today's practice, and the button that opens it.
class FourThoughtsPracticeSection extends ConsumerStatefulWidget {
  const FourThoughtsPracticeSection({super.key});

  @override
  ConsumerState<FourThoughtsPracticeSection> createState() =>
      _FourThoughtsPracticeSectionState();
}

class _FourThoughtsPracticeSectionState
    extends ConsumerState<FourThoughtsPracticeSection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // It may be another day by the time they come back.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final practice = ref
        .watch(fourThoughtsPracticeProvider)
        .at(ref.watch(fourThoughtsClockProvider)());
    final done = practice.done;
    final partway = done > 0;

    final String title;
    final String subtitle;
    if (practice.finished) {
      title = l10n.four_thoughts_practice_done_title;
      subtitle =
          partway
              ? l10n.four_thoughts_practice_partway_again(done)
              : l10n.four_thoughts_practice_done_subtitle;
    } else if (partway) {
      title = l10n.four_thoughts_practice_partway_title;
      subtitle = l10n.four_thoughts_practice_partway_subtitle(done);
    } else {
      title = l10n.four_thoughts_practice_title;
      subtitle = l10n.four_thoughts_practice_subtitle(
        practice.minutes * fourThoughts.length,
      );
    }

    void open() => context.pushNamed('home-four-thoughts');

    return ColoredBox(
      color: fourThoughtsMaroon,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: fourThoughtsTitleStyle(context, size: 20),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: fourThoughtsSecondaryText,
                    ),
                  ),
                ],
              ),
            ),
            if (practice.finished && !partway)
              FourThoughtsButton.outlined(
                label: l10n.four_thoughts_practice_again,
                compact: true,
                onPressed: open,
              )
            else
              FourThoughtsButton(
                label:
                    partway
                        ? l10n.four_thoughts_practice_continue
                        : l10n.four_thoughts_time_begin,
                compact: true,
                onPressed: open,
              ),
          ],
        ),
      ),
    );
  }
}
