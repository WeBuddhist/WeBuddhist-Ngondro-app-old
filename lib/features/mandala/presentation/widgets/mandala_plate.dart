import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/hands_free/hands_free_run.dart';

/// The offering plate from above with its heaps, as large as its parent.
///
/// PLACEHOLDER: the text only says to place heaps. Which ones, their order,
/// shapes and colours, and east at the bottom have to be approved by a
/// practitioner before release.
class MandalaPlate extends StatelessWidget {
  const MandalaPlate({super.key, this.isNumbered = false}) : run = null;

  /// Hands-free: one heap after another while offering, and all of them wiped
  /// off after it.
  const MandalaPlate.live(HandsFreeRun this.run, {super.key})
    : isNumbered = false;

  final bool isNumbered;
  final HandsFreeRun? run;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _PlatePainter(
        isNumbered: isNumbered,
        split: run?.split,
        stage: run?.stage,
        progress: run?.progress,
      ),
    ),
  );
}

/// How much of heap [index] shows, from 0 to 1, when [progress] of a round is
/// over and [split] of it is for offering.
double mandalaHeapShown(int index, double progress, double split) =>
    progress < split
        // A little less than its share for each, so that the last one is seen.
        ? (progress / split * (_heaps.length + 0.6) - index).clamp(0, 1)
        : (1 - (progress - split) / (1 - split) * 1.6).clamp(0, 1);

/// On a plate 240 wide, in the order they are placed: Mount Meru, the
/// continents of the east, south, west and north, the sun and the moon.
final List<({Path path, Color color, Offset middle})> _heaps = [
  (
    path: Path()..addRect(const Rect.fromLTRB(96, 96, 144, 144)),
    color: const Color(0xFFE3B85F),
    middle: const Offset(120, 120),
  ),
  (
    path:
        Path()
          ..moveTo(98, 176)
          ..lineTo(142, 176)
          ..arcToPoint(const Offset(98, 176), radius: const Radius.circular(22))
          ..close(),
    color: AppColors.surfaceWhite,
    middle: const Offset(120, 185),
  ),
  (
    path:
        Path()..addPolygon(const [
          Offset(64, 100),
          Offset(64, 140),
          Offset(42, 130),
          Offset(42, 110),
        ], true),
    color: const Color(0xFF7FA3CF),
    middle: const Offset(54, 120),
  ),
  (
    path:
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(120, 53), radius: 17)),
    color: const Color(0xFFD9705F),
    middle: const Offset(120, 53),
  ),
  (
    path: Path()..addRect(const Rect.fromLTRB(174, 104, 204, 136)),
    color: const Color(0xFF8FB58A),
    middle: const Offset(189, 120),
  ),
  (
    path:
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(168, 72), radius: 11)),
    color: const Color(0xFFF2A53C),
    middle: const Offset(168, 72),
  ),
  (
    path:
        Path()
          ..moveTo(80, 57)
          ..arcToPoint(
            const Offset(85, 82),
            radius: const Radius.circular(15),
            largeArc: true,
            clockwise: false,
          )
          ..arcToPoint(const Offset(80, 57), radius: const Radius.circular(20))
          ..close(),
    color: const Color(0xFFF4ECE6),
    middle: const Offset(68, 72),
  ),
];

/// The upper terraces of Mount Meru.
const _terraces = [
  (Rect.fromLTRB(105, 105, 135, 135), Color(0xFFF0D08C)),
  (Rect.fromLTRB(113, 113, 127, 127), AppColors.surfaceWhite),
];

class _PlatePainter extends CustomPainter {
  _PlatePainter({
    required this.isNumbered,
    required this.split,
    required this.stage,
    required this.progress,
  }) : super(repaint: progress);

  final bool isNumbered;
  final double? split;
  final HandsFreeStage? stage;
  final ValueListenable<double>? progress;

  static const _width = 240.0;
  static const _rimEdge = Color(0xFF8A6220);
  static const _rim = Color(0xFFC99A45);
  static const _ground = Color(0xFF5F2130);

  @override
  void paint(Canvas canvas, Size size) {
    const middle = Offset(_width / 2, _width / 2);
    canvas
      ..scale(size.shortestSide / _width)
      ..drawCircle(middle, 116, Paint()..color = _rimEdge)
      ..drawCircle(middle, 111, Paint()..color = _rim)
      ..drawCircle(middle, 104, Paint()..color = _ground);
    const dots = 100;
    for (var i = 0; i < dots; i++) {
      canvas.drawCircle(
        middle + Offset.fromDirection(2 * pi * i / dots, 97),
        0.7,
        Paint()..color = _rim,
      );
    }
    for (final (i, heap) in _heaps.indexed) {
      final shown = _shown(i);
      if (shown <= 0) continue;
      final fades = shown < 1;
      if (fades) {
        canvas.saveLayer(
          heap.path.getBounds().inflate(2),
          Paint()..color = Colors.white.withValues(alpha: shown),
        );
      }
      _paintHeap(canvas, heap.path, heap.color);
      if (i == 0) {
        for (final (terrace, color) in _terraces) {
          _paintHeap(canvas, Path()..addRect(terrace), color);
        }
      }
      if (fades) canvas.restore();
      if (isNumbered) _paintNumber(canvas, i + 1, heap.middle);
    }
  }

  double _shown(int index) => switch (stage) {
    null || HandsFreeStage.done => 1,
    HandsFreeStage.ready => 0,
    _ => mandalaHeapShown(index, progress!.value, split!),
  };

  void _paintHeap(Canvas canvas, Path path, Color color) =>
      canvas
        ..drawPath(path, Paint()..color = color)
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeJoin = StrokeJoin.round
            ..color = fourThoughtsInk,
        );

  void _paintNumber(Canvas canvas, int number, Offset middle) {
    final text = TextPainter(
      text: TextSpan(
        text: '$number',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: fourThoughtsInk,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text
      ..paint(canvas, middle - text.size.center(Offset.zero))
      ..dispose();
  }

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.isNumbered != isNumbered ||
      old.split != split ||
      old.stage != stage ||
      old.progress != progress;
}
