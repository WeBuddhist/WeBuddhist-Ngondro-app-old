import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';

/// At the top of a practice page.
class FourThoughtsRoundButton extends StatelessWidget {
  const FourThoughtsRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// For screen readers, and shown on a long press.
  final String label;
  final VoidCallback onPressed;

  static const _size = 34.0;
  static const iconSize = 18.0;

  static ButtonStyle style(BuildContext context) => IconButton.styleFrom(
    foregroundColor: FourThoughtsColors.of(context).text,
    padding: EdgeInsets.zero,
    minimumSize: const Size.square(_size),
    fixedSize: const Size.square(_size),
    // Looks small, but still takes taps on 48 points.
    tapTargetSize: MaterialTapTargetSize.padded,
  );

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: iconSize),
      style: style(context),
    );
  }
}
