import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/refuge/presentation/providers/refuge_count_provider.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_numbers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// On Home, below the four thoughts: how far refuge has come, and the ways to
/// go on with it.
class RefugeSection extends ConsumerStatefulWidget {
  const RefugeSection({super.key});

  @override
  ConsumerState<RefugeSection> createState() => _RefugeSectionState();
}

class _RefugeSectionState extends ConsumerState<RefugeSection> {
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
    final colors = Theme.of(context).colorScheme;
    final softer = colors.onSurface.withValues(alpha: 0.7);
    final count = ref
        .watch(refugeCountProvider)
        ?.at(ref.watch(fourThoughtsClockProvider)());
    final isStarted = count != null && count.isStarted;

    final String status;
    if (count == null) {
      status = '';
    } else if (isStarted) {
      status = l10n.refuge_total(
        refugeNumber(context, count.total),
        refugeNumber(context, count.goal),
      );
    } else {
      status = l10n.refuge_not_started;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.refuge_title,
                        style: fourThoughtsTitleStyle(
                          context,
                          size: 19,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(status, style: TextStyle(fontSize: 13, color: softer)),
                  ],
                ),
              ),
              FourThoughtsButton(
                label:
                    isStarted
                        ? l10n.four_thoughts_practice_continue
                        : l10n.four_thoughts_time_begin,
                color: fourThoughtsDeepMaroon,
                textColor: AppColors.surfaceWhite,
                compact: true,
                onPressed: () => context.pushNamed('home-refuge'),
              ),
            ],
          ),
          if (isStarted) ...[
            const SizedBox(height: 12),
            RefugeBar(
              progress: count.progress,
              color: colors.primary,
              trackColor: colors.onSurface.withValues(alpha: 0.1),
            ),
            // Below each other when large text leaves no room side by side.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(
                  count.today > 0
                      ? l10n.refuge_today(refugeNumber(context, count.today))
                      : l10n.refuge_none_today,
                  style: TextStyle(fontSize: 14, color: colors.onSurface),
                ),
                TextButton(
                  onPressed:
                      () => context.pushNamed(
                        'home-refuge',
                        queryParameters: {'add': '1'},
                      ),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: Text(
                    l10n.refuge_add_by_hand,
                    style: const TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// How much of all the rounds is done. A little shows from the first one.
class RefugeBar extends StatelessWidget {
  const RefugeBar({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 8),
    painter: _BarPainter(
      progress: progress,
      color: color,
      trackColor: trackColor,
      fromRight: Directionality.of(context) == TextDirection.rtl,
    ),
  );
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.fromRight,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    void bar(double width, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          fromRight ? size.width - width : 0,
          0,
          width,
          size.height,
        ),
        radius,
      ),
      Paint()..color = color,
    );
    bar(size.width, trackColor);
    if (progress > 0) bar(max(size.height, size.width * progress), color);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.fromRight != fromRight;
}
