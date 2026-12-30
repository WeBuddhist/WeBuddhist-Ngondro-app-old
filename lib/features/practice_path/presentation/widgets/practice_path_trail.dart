import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_step.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

/// The steps of one practice, winding down the page.
class PracticePathTrail extends StatelessWidget {
  const PracticePathTrail({
    super.key,
    required this.level,
    required this.picture,
    required this.bendsRight,
    required this.closedHint,
    required this.shownStep,
    required this.bubbleKey,
    required this.onStep,
    required this.onLocked,
    required this.onEntry,
  });

  final PracticePathLevel level;
  final Widget Function(double size) picture;

  /// Every other practice bends the other way.
  final bool bendsRight;

  /// For screen readers, on the steps of a closed practice.
  final String closedHint;

  /// The step whose bubble is open.
  final int? shownStep;
  final Key bubbleKey;

  /// A tap on a step; null for one beside them all.
  final ValueChanged<int?> onStep;
  final VoidCallback onLocked;
  final ValueChanged<PracticeEntry> onEntry;

  static const _bends = [0.0, -44.0, -64.0, -44.0, 0.0, 26.0];
  static const _first = 56.0;
  static const _gap = 90.0;
  static const _stepSize = 62.0;
  static const _lastSize = 76.0;
  static const _ringSize = 90.0;
  static const _pictureSize = 116.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(context, constraints.maxWidth),
  );

  Widget _build(BuildContext context, double width) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final steps = level.steps;
    final last = steps.length - 1;
    final current = level.current;
    // Steps are to this side of the picture, their numbers further out.
    final side = bendsRight ? -1 : 1;
    final centers = [
      for (var i = 0; i <= last; i++)
        Offset(
          width / 2 + _bends[i % _bends.length] * side,
          _first + i * _gap + (i == last ? 8 : 0),
        ),
    ];
    // Clear of the button beside the step under way.
    final pictureTop =
        _first +
        _gap * (current == 1 || current == 2 ? 3.5 : 1.5) -
        _pictureSize / 2;
    final pictureCenter = width / 2 + side * min(104, width / 2 - 74);
    final shown = shownStep;

    /// At one side of a step, up to [edge] from the side of the page.
    Widget beside(
      Offset center, {
      required bool outside,
      required double distance,
      required double edge,
      required Widget child,
    }) {
      final onLeft = outside == (side > 0);
      return Positioned(
        top: center.dy - 24,
        height: 48,
        left: onLeft ? edge : center.dx + distance,
        right: onLeft ? width - center.dx + distance : edge,
        child: Align(
          alignment: onLeft ? Alignment.centerRight : Alignment.centerLeft,
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: shown == null ? null : () => onStep(null),
      child: Stack(
        children: [
          SizedBox(width: width, height: centers.last.dy + 68),
          if (steps.length > 3)
            Positioned(
              left: pictureCenter - _pictureSize / 2,
              top: pictureTop,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: level.isOpen ? 1 : 0.45,
                  child: Container(
                    width: _pictureSize,
                    height: _pictureSize,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surfaceContainer,
                    ),
                    child: ClipOval(child: picture(_pictureSize - 8)),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: CustomPaint(
              painter: _BeadsPainter(
                centers: centers,
                reached: [for (var i = 0; i <= last; i++) level.isReached(i)],
                ringed: current,
                color: pathGold.face,
                trackColor: pathUnlit(context).withValues(alpha: 0.7),
              ),
            ),
          ),
          if (current != null)
            Positioned(
              left: centers[current].dx - _ringSize / 2,
              top: centers[current].dy - _ringSize / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: pathGlass(context).knob,
                ),
                child: PracticeRing(
                  size: _ringSize,
                  progress: level.currentProgress,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          for (final (i, center) in centers.indexed) ...[
            Positioned(
              left: center.dx - (i == last ? _lastSize : _stepSize) / 2,
              top: center.dy - (i == last ? _lastSize : _stepSize) / 2,
              child: PracticePathStep(
                size: i == last ? _lastSize : _stepSize,
                state:
                    !level.isOpen
                        ? PathStepState.locked
                        : level.isReached(i)
                        ? PathStepState.reached
                        : i == current
                        ? PathStepState.current
                        : PathStepState.later,
                progress: level.currentProgress,
                label: practiceNumber(context, steps[i]),
                hint: level.isOpen ? _hint(context, i) : closedHint,
                onTap: level.isOpen ? () => onStep(i) : onLocked,
              ),
            ),
            beside(
              center,
              outside: true,
              distance: i == current || i == last ? 54 : 42,
              edge: 6,
              child: ExcludeSemantics(
                child: Text(
                  practiceNumber(context, steps[i]),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        i == current ? FontWeight.w700 : FontWeight.w500,
                    color:
                        level.isReached(i)
                            ? practiceAccent(context, gold: true)
                            : colors.onSurface.withValues(
                              alpha: i == current ? 1 : 0.7,
                            ),
                  ),
                ),
              ),
            ),
          ],
          if (current != null && shown == null)
            beside(
              centers[current],
              outside: false,
              distance: 56,
              edge: 12,
              child: _GoOn(
                label: _goLabel(context),
                onPressed: () => onEntry(PracticeEntry.practice),
              ),
            ),
          if (shown != null && shown <= last)
            Padding(
              key: bubbleKey,
              padding: EdgeInsets.only(top: centers[shown].dy + 44, bottom: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: _Bubble(
                      number: practiceNumber(context, steps[shown]),
                      hint: _hint(context, shown),
                      today:
                          shown == current && level.count.today > 0
                              ? l10n.refuge_today(
                                practiceNumber(context, level.count.today),
                              )
                              : null,
                      pointsAt: centers[shown].dx - width / 2,
                      goLabel: _goLabel(context),
                      onAdd:
                          level.count.isStarted
                              ? () => onEntry(PracticeEntry.addByHand)
                              : null,
                      onGo: () => onEntry(PracticeEntry.practice),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _goLabel(BuildContext context) =>
      level.count.isStarted
          ? context.l10n.four_thoughts_practice_continue
          : context.l10n.four_thoughts_time_begin;

  String _hint(BuildContext context, int index) =>
      level.isReached(index)
          ? context.l10n.practice_path_step_reached
          : context.l10n.refuge_to_go(
            practiceNumber(context, level.steps[index] - level.count.total),
          );
}

/// Beside the step under way.
class _GoOn extends StatelessWidget {
  const _GoOn({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tone = pathGlass(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: tone.face,
        foregroundColor: practiceAccent(context),
        minimumSize: const Size(88, 40),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        side: BorderSide(color: tone.edge),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Below a step that was tapped: how far it is, and the ways to go on.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.number,
    required this.hint,
    required this.today,
    required this.pointsAt,
    required this.goLabel,
    required this.onAdd,
    required this.onGo,
  });

  final String number;
  final String hint;
  final String? today;

  /// From the middle of the bubble.
  final double pointsAt;
  final String goLabel;
  final VoidCallback? onAdd;
  final VoidCallback onGo;

  static const _tip = 16.0;

  @override
  Widget build(BuildContext context) {
    final onAdd = this.onAdd;
    // Light, so that the glass above stays readable when this passes behind it.
    final face = Theme.of(context).colorScheme.surfaceContainer;
    final tone = pathGlass(context);
    final small = TextStyle(fontSize: 13, color: tone.softInk);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: -_tip / 2 + 1,
          child: Transform.translate(
            offset: Offset(pointsAt, 0),
            child: Transform.rotate(
              angle: pi / 4,
              child: ColoredBox(
                color: face,
                child: const SizedBox.square(dimension: _tip),
              ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 14),
          decoration: BoxDecoration(
            color: face,
            borderRadius: BorderRadius.circular(pathCardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: fourThoughtsTitleStyle(
                  context,
                  size: 21,
                  color: tone.ink,
                ),
              ),
              const SizedBox(height: 2),
              Wrap(
                spacing: 12,
                children: [
                  Text(hint, style: small),
                  if (today case final today?) Text(today, style: small),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                spacing: 10,
                children: [
                  if (onAdd != null)
                    Expanded(
                      child: _BubbleButton(
                        label: context.l10n.refuge_add_by_hand,
                        isQuiet: true,
                        onPressed: onAdd,
                      ),
                    ),
                  Expanded(
                    child: _BubbleButton(label: goLabel, onPressed: onGo),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BubbleButton extends StatelessWidget {
  const _BubbleButton({
    required this.label,
    required this.onPressed,
    this.isQuiet = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isQuiet;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: isQuiet ? null : fourThoughtsDeepMaroon,
      foregroundColor:
          isQuiet ? practiceAccent(context) : AppColors.surfaceWhite,
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      side: isQuiet ? BorderSide(color: pathGlass(context).knobEdge) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  );
}

/// Three beads from each step to the next, gold once the first is reached.
class _BeadsPainter extends CustomPainter {
  const _BeadsPainter({
    required this.centers,
    required this.reached,
    required this.ringed,
    required this.color,
    required this.trackColor,
  });

  final List<Offset> centers;
  final List<bool> reached;

  /// The step in the ring, where the beads end.
  final int? ringed;
  final Color color;
  final Color trackColor;

  static const _ringEdge = PracticePathTrail._ringSize / 2 + 2;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < centers.length - 1; i++) {
      final paint = Paint()..color = reached[i] ? color : trackColor;
      for (final along in const [0.43, 0.51, 0.59]) {
        final bead = Offset.lerp(centers[i], centers[i + 1], along)!;
        if (ringed case final ringed?
            when (bead - centers[ringed]).distance < _ringEdge) {
          continue;
        }
        canvas.drawCircle(bead, 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) => true;
}
