import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';

/// A ring in two parts, as long as their times: gold for reciting, then a
/// stronger one for what follows. In one part when [split] is 1.
class HandsFreeRingPainter extends CustomPainter {
  HandsFreeRingPainter(
    this.progress, {
    required this.split,
    required this.colors,
  }) : super(repaint: progress);

  /// Of the whole ring.
  final ValueListenable<double> progress;

  /// Where the second part begins.
  final double split;
  final FourThoughtsColors colors;

  static const _width = 9.0;

  /// Between the round ends of the two parts.
  static const _gap = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_width / 2);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width;
    if (split >= 1) {
      canvas.drawOval(ring, paint..color = colors.track);
      _arc(canvas, ring, paint..color = colors.gold, 0, progress.value);
      return;
    }
    paint.strokeCap = StrokeCap.round;
    // Taken off both ends of each part, with the round ends.
    final inset = (_width + _gap) / 2 / (pi * ring.width);
    for (final (from, to, color) in [
      (0.0, split, colors.gold),
      (split, 1.0, colors.strong),
    ]) {
      final start = from + inset;
      final length = max(0.0, to - from - 2 * inset);
      _arc(canvas, ring, paint..color = colors.track, start, length);
      final done = ((progress.value - from) / (to - from)).clamp(0.0, 1.0);
      if (done > 0) {
        _arc(canvas, ring, paint..color = color, start, length * done);
      }
    }
  }

  /// From the top; both as a share of the ring.
  void _arc(
    Canvas canvas,
    Rect ring,
    Paint paint,
    double start,
    double length,
  ) => canvas.drawArc(
    ring,
    2 * pi * start - pi / 2,
    2 * pi * length,
    false,
    paint,
  );

  @override
  bool shouldRepaint(HandsFreeRingPainter old) =>
      old.progress != progress ||
      old.split != split ||
      old.colors.ground != colors.ground;
}
