import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';

/// Links and small words that stand out, on a card.
Color practiceAccent(BuildContext context, {bool gold = false}) =>
    Theme.of(context).brightness == Brightness.dark
        ? fourThoughtsGold
        : gold
        ? const Color(0xFF8A5A12)
        : fourThoughtsDeepMaroon;

/// How far a practice has come, in rings and bars.
Color practiceProgressColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? fourThoughtsGold
        : Theme.of(context).colorScheme.primary;

/// Around the counted practices, on Home and on their pages.
class PracticeCard extends StatelessWidget {
  const PracticeCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color,
  });

  final Widget child;
  final EdgeInsets padding;

  /// The theme's, when null.
  final Color? color;

  static const radius = 24.0;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: fourThoughtsInk.withValues(alpha: 0.07),
          offset: const Offset(0, 6),
          blurRadius: 20,
        ),
      ],
    ),
    child: child,
  );
}

/// A picture in a ring, gold as far as [progress] has come. A little shows from
/// the first one.
class PracticeRing extends StatelessWidget {
  const PracticeRing({
    super.key,
    required this.size,
    required this.progress,
    required this.child,
  });

  final double size;
  final double progress;

  /// Made round, and as large as the ring leaves room for.
  final Widget child;

  static const width = 5.0;
  static const gap = 3.0;

  /// Of the picture in a ring of [size].
  static double pictureSize(double size) => size - 2 * (width + gap);

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RingPainter(
      progress: progress,
      color: practiceProgressColor(context),
      trackColor: practiceProgressColor(context).withValues(alpha: 0.18),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Padding(
        padding: const EdgeInsets.all(width + gap),
        child: ClipOval(child: child),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(PracticeRing.width / 2);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = PracticeRing.width
          ..strokeCap = StrokeCap.round
          ..color = trackColor;
    canvas.drawOval(ring, paint);
    if (progress <= 0) return;
    canvas.drawArc(
      ring,
      -pi / 2,
      2 * pi * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}
