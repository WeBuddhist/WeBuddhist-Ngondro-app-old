import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

/// A butter lamp, lit for a step that is reached.
class PracticePathLamp extends StatelessWidget {
  /// Reached: a full flame, and its glow.
  const PracticePathLamp.lit({super.key, required this.size})
    : _flame = 1,
      _isGold = true;

  /// Under way: the flame grows with [progress], from 0 to 1. None at 0.
  const PracticePathLamp.underWay({
    super.key,
    required this.size,
    required double progress,
  }) : _flame = progress > 0 ? 0.45 + 0.4 * progress : 0,
       _isGold = true;

  /// Still to come.
  const PracticePathLamp.unlit({super.key, required this.size})
    : _flame = 0,
      _isGold = false;

  final double size;
  final double _flame;
  final bool _isGold;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _LampPainter(
      cup: _isGold ? pathGold.face : pathUnlit(context),
      flame: _flame,
      glow: _flame == 1 ? pathGlow(context) : null,
    ),
  );
}

class _LampPainter extends CustomPainter {
  const _LampPainter({
    required this.cup,
    required this.flame,
    required this.glow,
  });

  final Color cup;

  /// Its size, from 0 to 1.
  final double flame;
  final Color? glow;

  /// The lamp is drawn on a square of this size, then scaled.
  static const _box = 62.0;

  static final _cup =
      Path()
        ..moveTo(-19.6, -2.8)
        ..lineTo(19.6, -2.8)
        ..cubicTo(19.6, 7, 12.6, 12.6, 4.2, 14.7)
        ..lineTo(4.2, 18.2)
        ..cubicTo(4.2, 21, 11.2, 22.4, 14, 26.6)
        ..lineTo(-14, 26.6)
        ..cubicTo(-11.2, 22.4, -4.2, 21, -4.2, 18.2)
        ..lineTo(-4.2, 14.7)
        ..cubicTo(-12.6, 12.6, -19.6, 7, -19.6, -2.8)
        ..close();

  /// From its foot up.
  static final _flame =
      Path()
        ..moveTo(0, -25.2)
        ..cubicTo(2.8, -18.2, 8.4, -14, 8.4, -7.7)
        ..arcToPoint(
          const Offset(-8.4, -7.7),
          radius: const Radius.circular(8.4),
        )
        ..cubicTo(-8.4, -14, -2.8, -18.2, 0, -25.2)
        ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / _box);
    if (glow case final glow?) {
      canvas.drawCircle(const Offset(0, -14), 29, Paint()..color = glow);
    }
    canvas
      ..translate(0, 5)
      ..drawPath(_cup, Paint()..color = cup);
    if (flame > 0) {
      canvas
        ..translate(0, -4.2)
        ..scale(flame)
        ..drawPath(_flame, Paint()..color = pathFlame);
    }
  }

  @override
  bool shouldRepaint(_LampPainter old) =>
      old.cup != cup || old.flame != flame || old.glow != glow;
}
