import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';

/// A mala of 108 beads in a ring, clockwise from the top: gold for the [done]
/// ones.
class PracticeBeadsPainter extends CustomPainter {
  const PracticeBeadsPainter(this.done, {required this.colors});

  final int done;
  final FourThoughtsColors colors;

  /// Of the space from one bead to the next.
  static const _share = 0.72;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    const turn = 2 * pi / PracticeCount.mala;
    final bead = radius * turn * _share / 2;
    final middle = size.center(Offset.zero);
    for (var i = 0; i < PracticeCount.mala; i++) {
      canvas.drawCircle(
        middle + Offset.fromDirection(i * turn - pi / 2, radius - bead),
        bead,
        Paint()..color = i < done ? colors.gold : colors.track,
      );
    }
  }

  @override
  bool shouldRepaint(PracticeBeadsPainter old) =>
      old.done != done || old.colors.ground != colors.ground;
}
