import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts_practice.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';

/// Before the first thought: how long to stay with each one.
class FourThoughtsTime extends StatelessWidget {
  const FourThoughtsTime({
    super.key,
    required this.minutes,
    required this.onChanged,
    required this.onBegin,
    required this.onClose,
  });

  final int minutes;
  final ValueChanged<int> onChanged;
  final VoidCallback onBegin;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;

    return FourThoughtsPage(
      color: theme.scaffoldBackgroundColor,
      alignment: Alignment.topCenter,
      leading: FourThoughtsRoundButton(
        icon: AppAssets.arrowLeft,
        label: l10n.back,
        onPressed: onClose,
      ),
      footer: FourThoughtsButton(
        label: l10n.four_thoughts_time_begin,
        color: fourThoughtsDeepMaroon,
        textColor: AppColors.surfaceWhite,
        onPressed: onBegin,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.four_thoughts_time_title,
              style: fourThoughtsTitleStyle(context, size: 32, color: ink),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.four_thoughts_time_subtitle,
            style: TextStyle(fontSize: 16, color: ink.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 24),
          for (final choice in fourThoughtsMinutes) ...[
            _Choice(
              minutes: choice,
              selected: choice == minutes,
              onTap: () => onChanged(choice),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color =
        selected ? AppColors.surfaceWhite : theme.colorScheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? fourThoughtsDeepMaroon : theme.cardColor,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected ? fourThoughtsDeepMaroon : fourThoughtsLine,
          ),
          borderRadius: BorderRadius.circular(Brand.radiusCard * 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              // Below each other when large text leaves no room side by side.
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(
                        l10n.four_thoughts_time_minutes(minutes),
                        style: fourThoughtsTitleStyle(
                          context,
                          size: 28,
                          color: color,
                        ),
                      ),
                      Text(
                        l10n.four_thoughts_time_total(
                          minutes * fourThoughts.length,
                        ),
                        style: TextStyle(fontSize: 16, color: color),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
