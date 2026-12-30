import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// On Home, below the four thoughts: how far a counted practice has come, and
/// the ways to go on with it.
class PracticeCountSection extends ConsumerStatefulWidget {
  const PracticeCountSection({
    super.key,
    required this.title,
    required this.picture,
    required this.provider,
    required this.routeName,
    this.isOpen = true,
    this.onOpen,
  });

  final String title;

  /// Given its size, in the ring that shows how far the practice has come.
  final Widget Function(double size) picture;
  final PracticeCountProvider provider;

  /// Opens the practice, at the page a [PracticeEntry] names.
  final String routeName;

  /// Folded, it is only a line, and a tap calls [onOpen].
  final bool isOpen;
  final VoidCallback? onOpen;

  @override
  ConsumerState<PracticeCountSection> createState() =>
      _PracticeCountSectionState();
}

class _PracticeCountSectionState extends ConsumerState<PracticeCountSection> {
  static const _ringSize = 56.0;
  static const _foldedRingSize = 44.0;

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

  void _open(PracticeEntry entry) =>
      context.pushNamed(widget.routeName, queryParameters: entry.query);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final count = ref
        .watch(widget.provider)
        ?.at(ref.watch(fourThoughtsClockProvider)());
    final isStarted = count != null && count.isStarted;

    final String status;
    if (count == null) {
      status = '';
    } else if (isStarted) {
      status = l10n.refuge_total(
        practiceNumber(context, count.total),
        practiceNumber(context, count.goal),
      );
    } else {
      status = l10n.refuge_not_started;
    }

    final ringSize = widget.isOpen ? _ringSize : _foldedRingSize;
    final ring = PracticeRing(
      size: ringSize,
      progress: count?.progress ?? 0,
      child: widget.picture(PracticeRing.pictureSize(ringSize)),
    );
    final title = Text(
      widget.title,
      style: fourThoughtsTitleStyle(context, size: 17, color: colors.onSurface),
    );
    final total = Text(
      status,
      style: TextStyle(
        fontSize: 13,
        color: colors.onSurface.withValues(alpha: 0.7),
      ),
    );
    if (!widget.isOpen) {
      return PracticeCard(
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            button: true,
            expanded: false,
            child: InkWell(
              onTap: widget.onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    ring,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [title, total],
                      ),
                    ),
                    Icon(
                      AppAssets.caretDown,
                      size: 18,
                      color: colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return PracticeCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 12,
            children: [
              ring,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: title),
                    total,
                    if (isStarted)
                      Text(
                        count.today > 0
                            ? l10n.refuge_today(
                              practiceNumber(context, count.today),
                            )
                            : l10n.refuge_none_today,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: practiceAccent(context, gold: true),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          // Below each other when large text leaves no room side by side.
          Wrap(
            alignment:
                isStarted ? WrapAlignment.spaceBetween : WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              if (isStarted)
                Wrap(
                  children: [
                    PracticeTextLink(
                      label: l10n.refuge_add_by_hand,
                      quiet: true,
                      onTap: () => _open(PracticeEntry.addByHand),
                    ),
                    PracticeTextLink(
                      label: l10n.edit,
                      quiet: true,
                      onTap: () => _open(PracticeEntry.edit),
                    ),
                  ],
                ),
              FourThoughtsButton.card(
                label:
                    isStarted
                        ? l10n.four_thoughts_practice_continue
                        : l10n.four_thoughts_time_begin,
                compact: true,
                onPressed: () => _open(PracticeEntry.practice),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// How much of the goal is done. A little shows from the first one.
class PracticeBar extends StatelessWidget {
  const PracticeBar({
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
