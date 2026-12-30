import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';

// The practice's own colours, taken from the painting. They go with
// fourThoughtsBackground.
const fourThoughtsMaroon = Color(0xFF4A1420);
const fourThoughtsDeepMaroon = Color(0xFF5A1824);
const fourThoughtsTrack = Color(0xFF74303E);
const fourThoughtsGold = Color(0xFFE0B565);
const fourThoughtsLine = Color(0xFFC99AA2);
const fourThoughtsInk = Color(0xFF2E0B13);

/// The colours of the reflections and of hands-free counting, on the app's own
/// ground: cream like Home, or dark with the dark theme.
class FourThoughtsColors {
  const FourThoughtsColors._({
    required this.ground,
    required this.text,
    required this.softText,
    required this.strong,
    required this.gold,
    required this.goldText,
    required this.track,
    required this.line,
  });

  factory FourThoughtsColors.of(BuildContext context) {
    final theme = Theme.of(context);
    final ground = theme.scaffoldBackgroundColor;
    return theme.brightness == Brightness.dark
        ? FourThoughtsColors._(
          ground: ground,
          text: AppColors.surfaceWhite,
          softText: fourThoughtsSecondaryText,
          strong: AppColors.surfaceWhite,
          gold: fourThoughtsGold,
          goldText: fourThoughtsGold,
          track: fourThoughtsTrack,
          line: fourThoughtsLine,
        )
        : FourThoughtsColors._(
          ground: ground,
          text: const Color(0xFF3A1A20),
          softText: const Color(0xFF6B4A4E),
          strong: fourThoughtsDeepMaroon,
          gold: const Color(0xFFB8832A),
          goldText: const Color(0xFF8A5A12),
          track: const Color(0xFFE2D3C6),
          line: const Color(0xFF8E5A64),
        );
  }

  final Color ground;
  final Color text;

  /// For smaller words, under others.
  final Color softText;

  /// Stands out beside [gold]: what is under way now.
  final Color strong;

  /// For lines and shapes; [goldText] is for words.
  final Color gold;
  final Color goldText;

  /// Where a line has yet to fill.
  final Color track;

  /// Around buttons.
  final Color line;
}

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

/// The practice's button: maroon, or an outline for the quieter one. On a card
/// it is smaller.
class FourThoughtsButton extends StatelessWidget {
  const FourThoughtsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
  }) : _onCard = false,
       _isQuiet = false;

  const FourThoughtsButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
  }) : _onCard = false,
       _isQuiet = true;

  /// On a card, or on the light ground around it. [quiet] is the outline.
  const FourThoughtsButton.card({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
    bool quiet = false,
  }) : _onCard = true,
       _isQuiet = quiet;

  final String label;
  final VoidCallback? onPressed;

  /// Lower, and only as wide as its parent makes it.
  final bool compact;
  final bool _onCard;
  final bool _isQuiet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final own = FourThoughtsColors.of(context);
    final color =
        !_isQuiet
            ? fourThoughtsDeepMaroon
            : _onCard
            ? colors.surfaceContainer
            : Colors.transparent;
    final textColor =
        !_isQuiet
            ? AppColors.surfaceWhite
            : _onCard
            ? colors.onSurface
            : own.text;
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
        side:
            _isQuiet
                ? BorderSide(color: _onCard ? fourThoughtsLine : own.line)
                : null,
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

/// One bar for each thought: gold once done, and stronger for the one under way.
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
    final colors = FourThoughtsColors.of(context);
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
                          ? colors.gold
                          : i == current
                          ? colors.strong
                          : colors.track,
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

/// A line around the image, gold as far as [progress] has come: from the middle
/// of the top edge, all the way round.
class FourThoughtsEdgePainter extends CustomPainter {
  FourThoughtsEdgePainter(this.progress, {required this.colors})
    : super(repaint: progress);

  /// From 0 to 1.
  final ValueListenable<double> progress;
  final FourThoughtsColors colors;

  static const width = 3.0;
  static const radius = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(width / 2);
    const corner = Radius.circular(radius - width / 2);
    final edge =
        Path()
          ..moveTo(box.center.dx, box.top)
          ..lineTo(box.right - corner.x, box.top)
          ..arcToPoint(Offset(box.right, box.top + corner.y), radius: corner)
          ..lineTo(box.right, box.bottom - corner.y)
          ..arcToPoint(Offset(box.right - corner.x, box.bottom), radius: corner)
          ..lineTo(box.left + corner.x, box.bottom)
          ..arcToPoint(Offset(box.left, box.bottom - corner.y), radius: corner)
          ..lineTo(box.left, box.top + corner.y)
          ..arcToPoint(Offset(box.left + corner.x, box.top), radius: corner)
          ..close();
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = colors.track;
    canvas.drawPath(edge, paint);
    if (progress.value <= 0) return;
    final line = edge.computeMetrics().first;
    canvas.drawPath(
      line.extractPath(0, line.length * progress.value),
      paint..color = colors.gold,
    );
  }

  @override
  bool shouldRepaint(FourThoughtsEdgePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors.ground != colors.ground;
}
