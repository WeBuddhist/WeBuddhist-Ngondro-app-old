import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';

/// A shape: its face, its edge, and what is written on it.
typedef PathTone = ({Color face, Color edge, Color ink, Color softInk});

/// Done.
const pathGold = (
  face: Color(0xFFB8832A),
  edge: Color(0xFF80591A),
  ink: AppColors.surfaceWhite,
  softInk: AppColors.surfaceWhite,
);

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Still to come.
PathTone pathPale(BuildContext context) =>
    _isDark(context)
        ? (
          face: const Color(0xFF3B3431),
          edge: const Color(0xFF2A2422),
          ink: AppColors.surfaceWhite,
          softInk: const Color(0xFFB9ABA3),
        )
        : (
          face: const Color(0xFFE8DDD3),
          edge: const Color(0xFFCDBDB0),
          ink: fourThoughtsInk,
          softInk: const Color(0xFF6B4A51),
        );

/// Behind a step that was reached, on the page with the dedication.
PathTone pathCream(BuildContext context) =>
    _isDark(context)
        ? (
          face: const Color(0xFF43351D),
          edge: const Color(0xFF2E2413),
          ink: AppColors.surfaceWhite,
          softInk: const Color(0xFFD9C8A4),
        )
        : (
          face: const Color(0xFFF3E4C6),
          edge: const Color(0xFFDDC79C),
          ink: fourThoughtsInk,
          softInk: const Color(0xFF6B4A51),
        );

/// The flame of a butter lamp.
const pathFlame = Color(0xFFEE8A1D);

/// Behind a lit lamp.
Color pathGlow(BuildContext context) =>
    _isDark(context) ? const Color(0xFF4A3818) : const Color(0xFFFBE7B8);

/// A lamp that isn't lit yet.
Color pathUnlit(BuildContext context) =>
    _isDark(context) ? const Color(0xFF6A5F59) : const Color(0xFFC4B2A4);

const pathCardRadius = 18.0;

/// Frosted glass, and what is written on it.
typedef PathGlass =
    ({
      Color face,
      Color edge,
      Color faint,
      Color faintEdge,
      Color shadow,
      Color knob,
      Color knobEdge,
      Color ink,
      Color softInk,
    });

PathGlass pathGlass(BuildContext context) =>
    _isDark(context)
        ? const (
          face: Color(0x1FFFFFFF),
          edge: Color(0x52FFFFFF),
          faint: Color(0x0FFFFFFF),
          faintEdge: Color(0x33FFFFFF),
          shadow: Color(0x40000000),
          knob: Color(0x14FFFFFF),
          knobEdge: Color(0x4DFFFFFF),
          ink: AppColors.surfaceWhite,
          softInk: Color(0xFFD6C8C2),
        )
        : const (
          face: Color(0x94FFFFFF),
          edge: Color(0xF2FFFFFF),
          faint: Color(0x3DFFFFFF),
          faintEdge: Color(0xC0FFFFFF),
          shadow: Color(0x1F5A1824),
          knob: Color(0x73FFFFFF),
          knobEdge: Color(0x335A1824),
          ink: fourThoughtsInk,
          softInk: Color(0xFF6B4A51),
        );

/// Over the painting behind the path.
Color pathWash(BuildContext context) =>
    _isDark(context) ? const Color(0xD0140C0C) : const Color(0xD2F9EFE2);
