import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';

// The practice's own colours, taken from the painting. They go with
// fourThoughtsBackground.
const fourThoughtsMaroon = Color(0xFF4A1420);
const fourThoughtsDeepMaroon = Color(0xFF5A1824);
const fourThoughtsTrack = Color(0xFF74303E);
const fourThoughtsGold = Color(0xFFE0B565);
const fourThoughtsLine = Color(0xFFC99AA2);
const fourThoughtsInk = Color(0xFF2E0B13);

/// Large words in the reading font of the app's language.
TextStyle fourThoughtsTitleStyle(
  BuildContext context, {
  required double size,
  Color color = AppColors.surfaceWhite,
}) => TextStyle(
  fontFamily: AppFontConfig.getFontFamily(
    Localizations.localeOf(context).languageCode,
    FontType.content,
  ),
  fontSize: size,
  height:
      context.isTibetanLocale ? AppFontConfig.tibetanCompactLineHeight : 1.15,
  color: color,
);

/// The practice's button: gold, or an outline for the quieter one. On a card,
/// in the colours of the theme, maroon and smaller.
class FourThoughtsButton extends StatelessWidget {
  const FourThoughtsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = fourThoughtsGold,
    this.textColor = fourThoughtsInk,
    this.compact = false,
  }) : _lineColor = null,
       _onCard = false,
       _isQuiet = false;

  const FourThoughtsButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
  }) : color = Colors.transparent,
       textColor = AppColors.surfaceWhite,
       _lineColor = fourThoughtsLine,
       _onCard = false,
       _isQuiet = true;

  /// On a card, or on the light ground around it. [quiet] is the outline.
  const FourThoughtsButton.card({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
    bool quiet = false,
  }) : color = fourThoughtsDeepMaroon,
       textColor = AppColors.surfaceWhite,
       _lineColor = quiet ? fourThoughtsLine : null,
       _onCard = true,
       _isQuiet = quiet;

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;

  /// Lower, and only as wide as its parent makes it.
  final bool compact;
  final Color? _lineColor;
  final bool _onCard;
  final bool _isQuiet;

  @override
  Widget build(BuildContext context) {
    final lineColor = _lineColor;
    final colors = Theme.of(context).colorScheme;
    final color = _onCard && _isQuiet ? colors.surfaceContainer : this.color;
    final textColor = _onCard && _isQuiet ? colors.onSurface : this.textColor;
    final height = _onCard ? (compact ? 36.0 : 46.0) : (compact ? 44.0 : 56.0);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        disabledBackgroundColor:
            _onCard ? colors.onSurface.withValues(alpha: 0.1) : null,
        disabledForegroundColor:
            _onCard ? colors.onSurface.withValues(alpha: 0.7) : textColor,
        minimumSize: compact ? Size(0, height) : Size.fromHeight(height),
        padding: EdgeInsets.symmetric(
          horizontal: _onCard && compact ? 14 : 16,
          vertical: compact ? 8 : 12,
        ),
        tapTargetSize: _onCard ? MaterialTapTargetSize.shrinkWrap : null,
        side: lineColor == null ? null : BorderSide(color: lineColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.radiusButton * 1.0),
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: _onCard ? (compact ? 14 : 15) : (compact ? 15 : 17),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// One bar for each thought: gold once done, white for the one under way.
class FourThoughtsBars extends StatelessWidget {
  const FourThoughtsBars({
    super.key,
    required this.done,
    required this.label,
    this.current,
    this.height = 8,
  });

  final int done;
  final int? current;

  /// For screen readers.
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Row(
        spacing: 6,
        children: [
          for (var i = 0; i < fourThoughts.length; i++)
            Expanded(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color:
                      i < done
                          ? fourThoughtsGold
                          : i == current
                          ? AppColors.surfaceWhite
                          : fourThoughtsTrack,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A pair of folded hands.
class FourThoughtsHands extends StatelessWidget {
  const FourThoughtsHands({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * _HandsPainter.height / _HandsPainter.width),
    painter: const _HandsPainter(),
  );
}

class _HandsPainter extends CustomPainter {
  const _HandsPainter();

  static const width = 100.0;
  static const height = 108.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / width);
    _paintHand(canvas);
    // The other hand mirrors it.
    canvas
      ..translate(width, 0)
      ..scale(-1, 1);
    _paintHand(canvas);
  }

  void _paintHand(Canvas canvas) {
    final line =
        Paint()
          ..color = const Color(0xFF8A6220)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round;
    final hand =
        Path()
          ..moveTo(49, 5)
          ..cubicTo(43, 6, 40, 15, 39, 26)
          ..lineTo(36, 50)
          ..cubicTo(34, 62, 28, 71, 21, 79)
          ..lineTo(37, 94)
          ..cubicTo(43, 88, 47, 83, 49, 76)
          ..close();
    final cuff =
        Path()
          ..moveTo(18, 76)
          ..lineTo(40, 97)
          ..lineTo(33, 104)
          ..lineTo(11, 83)
          ..close();
    final fingers =
        Path()
          ..moveTo(44, 17)
          ..lineTo(42, 45)
          ..moveTo(49, 47)
          ..cubicTo(44, 49, 41, 55, 40, 62);
    canvas
      ..drawPath(hand, Paint()..color = fourThoughtsGold)
      ..drawPath(hand, line)
      ..drawPath(fingers, line)
      ..drawPath(cuff, Paint()..color = AppColors.surfaceWhite)
      ..drawPath(cuff, line);
  }

  @override
  bool shouldRepaint(_HandsPainter oldDelegate) => false;
}

/// A ring around the image, gold as far as [progress] has come.
class FourThoughtsRingPainter extends CustomPainter {
  FourThoughtsRingPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const _width = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_width / 2);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width
          ..color = fourThoughtsTrack;
    canvas.drawOval(ring, paint);
    canvas.drawArc(
      ring,
      -pi / 2,
      2 * pi * progress.value,
      false,
      paint..color = fourThoughtsGold,
    );
  }

  @override
  bool shouldRepaint(FourThoughtsRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
