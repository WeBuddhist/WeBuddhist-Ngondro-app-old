import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_lamp.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

enum PathStepState { reached, current, later, locked }

/// One step: a butter lamp that gives a little when pressed.
class PracticePathStep extends StatefulWidget {
  const PracticePathStep({
    super.key,
    required this.size,
    required this.state,
    required this.progress,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final double size;
  final PathStepState state;

  /// How far the step under way has come, from 0 to 1.
  final double progress;

  /// For screen readers: the number, and how it stands.
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  State<PracticePathStep> createState() => _PracticePathStepState();
}

class _PracticePathStepState extends State<PracticePathStep> {
  bool _pressed = false;

  void _press(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return Semantics(
      button: true,
      label: widget.label,
      value: widget.hint,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          child: switch (widget.state) {
            PathStepState.reached => PracticePathLamp.lit(size: size),
            PathStepState.current => PracticePathLamp.underWay(
              size: size,
              progress: widget.progress,
            ),
            PathStepState.later => PracticePathLamp.unlit(size: size),
            PathStepState.locked => Stack(
              alignment: Alignment.topCenter,
              children: [
                PracticePathLamp.unlit(size: size),
                // Where the flame will be.
                Padding(
                  padding: EdgeInsets.only(top: size * 0.2),
                  child: Icon(
                    AppAssets.lock,
                    size: 17,
                    color: pathPale(context).softInk.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          },
        ),
      ),
    );
  }
}
