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
import 'package:flutter_pecha/features/more/domain/entities/user_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// After the last thought: the good of the practice is given to everyone.
class FourThoughtsDedication extends StatelessWidget {
  const FourThoughtsDedication({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    return FourThoughtsPage(
      color: colors.ground,
      footer: FourThoughtsButton(
        label: l10n.four_thoughts_dedicate_finish,
        onPressed: onFinish,
      ),
      child: Column(
        children: [
          const FourThoughtsHands(width: 140),
          const SizedBox(height: 40),
          Semantics(
            header: true,
            child: Text(
              l10n.four_thoughts_dedicate,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colors.softText,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            fourThoughtsDedication,
            locale: const Locale('en'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFontConfig.getFontFamily('en', FontType.content),
              fontSize: 28,
              height: 1.3,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// The end: the streak with today in it. Guests, and people offline, see no
/// numbers.
class FourThoughtsCounted extends ConsumerWidget {
  const FourThoughtsCounted({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final isGuest = ref.watch(authProvider.select((auth) => auth.isGuest));
    final stats = ref.watch(fourThoughtsStreakProvider).valueOrNull;

    return FourThoughtsPage(
      color: colors.ground,
      alignment: Alignment.topCenter,
      footer: FourThoughtsButton(label: l10n.done, onPressed: onDone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.four_thoughts_practice_done_title,
              style: fourThoughtsTitleStyle(
                context,
                size: 36,
                color: colors.text,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.four_thoughts_practice_done_subtitle,
            style: TextStyle(fontSize: 16, color: colors.softText),
          ),
          const SizedBox(height: 48),
          if (stats != null)
            _Streak(stats: stats, today: ref.watch(fourThoughtsClockProvider)())
          else if (isGuest)
            FourThoughtsButton.outlined(
              label: l10n.four_thoughts_sign_in_to_keep,
              onPressed:
                  () =>
                      LoginDrawer.show(context, ref, feature: 'four_thoughts'),
            ),
        ],
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak({required this.stats, required this.today});

  final UserStats stats;
  final DateTime today;

  static const _flameColor = Color(0xFFE8630A);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = FourThoughtsColors.of(context);
    final days = stats.streak.current;
    final total = stats.activeDays;
    final label = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: colors.text,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            spacing: 12,
            children: [
              const Icon(AppAssets.flame, size: 72, color: _flameColor),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$days',
                    style: fourThoughtsTitleStyle(
                      context,
                      size: 96,
                      color: colors.text,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  l10n.four_thoughts_days_in_a_row(days),
                  style: label,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _Week(practised: stats.streak.week.toSet(), today: today),
        // Older servers don't send it.
        if (total > 0) ...[
          const SizedBox(height: 28),
          Divider(height: 1, color: colors.track),
          const SizedBox(height: 20),
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 12,
              children: [
                Text(
                  '$total',
                  style: fourThoughtsTitleStyle(
                    context,
                    size: 36,
                    color: colors.text,
                  ),
                ),
                Expanded(
                  child: Text(
                    l10n.four_thoughts_days_total(total),
                    style: TextStyle(fontSize: 16, color: colors.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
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
                  _date(day, colors),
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
      width: 40,
      height: 40,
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
