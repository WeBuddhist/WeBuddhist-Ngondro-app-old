import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';

/// One of a few, side by side. Without an action one can't be chosen; it is
/// faded when it isn't the one selected.
class PracticeChoices extends StatelessWidget {
  const PracticeChoices({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final List<VoidCallback?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Brand.radiusButton * 1.0),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(Brand.radiusButton + 4),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Semantics(
                selected: i == selected,
                child: TextButton(
                  onPressed: onSelected[i],
                  style: TextButton.styleFrom(
                    backgroundColor:
                        i == selected ? fourThoughtsDeepMaroon : null,
                    disabledBackgroundColor:
                        i == selected ? fourThoughtsDeepMaroon : null,
                    foregroundColor: i == selected ? Colors.white : ink,
                    disabledForegroundColor:
                        i == selected
                            ? Colors.white
                            : ink.withValues(alpha: 0.45),
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    shape: shape,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
