import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/auth/presentation/providers/state_providers.dart';
import 'package:flutter_pecha/features/auth/presentation/widgets/login_drawer.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// After the last thought: the good of the practice is given to everyone, and
/// below it the streak with today in it. Guests, and people offline, see no
/// numbers. While they load, grey shapes of the same size hold their place.
class FourThoughtsEnding extends ConsumerWidget {
  const FourThoughtsEnding({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final isGuest = ref.watch(authProvider.select((auth) => auth.isGuest));
    final streak = ref.watch(fourThoughtsStreakProvider);
    final stats = streak.valueOrNull;
    final loading = streak.isLoading && !isGuest;
    final still = MediaQuery.disableAnimationsOf(context);

    return FourThoughtsPage(
      color: colors.ground,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const Center(child: FourThoughtsHands(width: 96)),
          const SizedBox(height: 24),
          Text(
            fourThoughtsShortDedication,
            locale: const Locale('en'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFontConfig.getFontFamily('en', FontType.content),
              fontSize: 22,
              height: 1.35,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 32),
          PracticeCard(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            // Without an answer the card grows smaller, not all at once.
            child: AnimatedSize(
              duration:
                  still ? Duration.zero : const Duration(milliseconds: 250),
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.four_thoughts_practice_done_title,
                      textAlign: TextAlign.center,
                      style: fourThoughtsTitleStyle(
                        context,
                        size: 24,
                        color: colors.text,
                      ),
                    ),
                  ),
                  if (loading || stats != null) ...[
                    const SizedBox(height: 12),
                    ExcludeSemantics(
                      excluding: loading,
                      child: Skeletonizer(
                        enabled: loading,
                        effect: still ? const SolidColorEffect() : null,
                        child: Column(
                          spacing: 18,
                          children: [
                            _Streak(stats?.streak.current ?? 10),
                            _Week(
                              practised: {...?stats?.streak.week},
                              today: ref.watch(fourThoughtsClockProvider)(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else if (isGuest) ...[
                    const SizedBox(height: 18),
                    FourThoughtsButton.outlined(
                      label: l10n.four_thoughts_sign_in_to_keep,
                      compact: true,
                      onPressed:
                          () => LoginDrawer.show(
                            context,
                            ref,
                            feature: 'four_thoughts',
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          FourThoughtsButton(label: l10n.done, onPressed: onDone),
        ],
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak(this.days);

  final int days;

  static const _flameColor = Color(0xFFE8630A);

  @override
  Widget build(BuildContext context) {
    final colors = FourThoughtsColors.of(context);
    return MergeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 10,
          children: [
            const Icon(AppAssets.flame, size: 36, color: _flameColor),
            Text(
              '$days',
              style: fourThoughtsTitleStyle(
                context,
                size: 60,
                color: colors.text,
              ),
            ),
            Text(
              context.l10n.four_thoughts_days_in_a_row(days),
              style: TextStyle(fontSize: 16, color: colors.softText),
            ),
          ],
        ),
      ),
    );
  }
}

/// This week's days, Monday first: gold for each one practised, a stronger
/// ring around today.
class _Week extends StatelessWidget {
  const _Week({required this.practised, required this.today});

  /// Weekdays from 1, Monday.
  final Set<int> practised;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final names = [
      l10n.weekday_monday,
      l10n.weekday_tuesday,
      l10n.weekday_wednesday,
      l10n.weekday_thursday,
      l10n.weekday_friday,
      l10n.weekday_saturday,
      l10n.weekday_sunday,
    ];
    return Row(
      spacing: 4,
      children: [
        for (var day = 1; day <= 7; day++)
          Expanded(
            child: Semantics(
              selected: practised.contains(day),
              child: Column(
                spacing: 6,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      names[day - 1],
                      style: TextStyle(fontSize: 12, color: colors.softText),
                    ),
                  ),
                  // One round shape while it loads.
                  Skeleton.leaf(child: _date(day, colors)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _date(int day, FourThoughtsColors colors) {
    final done = practised.contains(day);
    final date = DateTime(
      today.year,
      today.month,
      today.day + day - today.weekday,
    );
    return Container(
      width: 34,
      height: 34,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? colors.gold : null,
        border: Border.all(
          width: day == today.weekday ? 2 : 1,
          color:
              day == today.weekday
                  ? colors.strong
                  : done
                  ? colors.gold
                  : colors.line,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${date.day}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: done ? fourThoughtsInk : colors.text,
          ),
        ),
      ),
    );
  }
}
