import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/vajrasattva/domain/vajrasattva_text.dart';

/// The moon at Vajrasattva's heart with the letter Hum on it, until there is a
/// painting of him.
class VajrasattvaMoon extends StatelessWidget {
  const VajrasattvaMoon({
    super.key,
    required this.size,
    this.showsMantra = false,
  });

  final double size;

  /// The hundred syllables around the letter: only legible on a large moon.
  final bool showsMantra;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(size),
      painter: _MoonPainter(showsMantra: showsMantra),
    ),
  );
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter({required this.showsMantra});

  final bool showsMantra;

  static const _moon = Color(0xFFF4ECE6);
  static const _syllableColor = Color(0xFF6B2331);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    canvas
      ..translate(radius, radius)
      ..drawCircle(Offset.zero, radius, Paint()..color = _moon);
    _paintSeed(canvas, radius * (showsMantra ? 0.68 : 0.98));
    if (showsMantra) _paintMantra(canvas, radius * 0.84);
  }

  void _paintSeed(Canvas canvas, double fontSize) {
    final seed = _text(
      vajrasattvaSeed,
      TextStyle(fontSize: fontSize, color: fourThoughtsDeepMaroon),
    );
    // The letter hangs from its line, below the middle of its box.
    seed
      ..paint(canvas, Offset(-seed.width / 2, -seed.height / 2))
      ..dispose();
  }

  /// Clockwise from the bottom, with the feet of the letters to the middle.
  void _paintMantra(Canvas canvas, double radius) {
    final syllables =
        vajrasattvaMantra
            .split(RegExp('[་། ]+'))
            .where((syllable) => syllable.isNotEmpty)
            .map((syllable) => '$syllable་')
            .toList();
    const measured = 10.0;
    double widthAt(double fontSize) => syllables.fold(0, (sum, syllable) {
      final text = _text(syllable, TextStyle(fontSize: fontSize));
      final width = text.width;
      text.dispose();
      return sum + width;
    });
    final around = 2 * pi * radius;
    final fontSize = measured * around * 0.97 / widthAt(measured);
    var angle = pi;
    for (final syllable in syllables) {
      final text = _text(
        syllable,
        TextStyle(fontSize: fontSize, color: _syllableColor),
      );
      final turn = text.width / radius;
      canvas
        ..save()
        ..rotate(angle + turn / 2)
        ..translate(-text.width / 2, -radius);
      text.paint(canvas, Offset.zero);
      canvas.restore();
      text.dispose();
      angle += turn;
    }
  }

  TextPainter _text(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: fourThoughtsTibetanStyle.merge(style)),
    textDirection: TextDirection.ltr,
    locale: const Locale('bo'),
  )..layout();

  @override
  bool shouldRepaint(_MoonPainter old) => old.showsMantra != showsMantra;
}
