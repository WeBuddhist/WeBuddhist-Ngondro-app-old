import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_glass.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

/// Above the steps of a practice: its name, and how far it has come.
class PracticePathHeader extends StatelessWidget {
  const PracticePathHeader({
    super.key,
    required this.title,
    required this.position,
    required this.level,
    required this.previousTitle,
    required this.onEntry,
    required this.onLocked,
    required this.onFold,
  });

  final String title;

  /// Which one it is, e.g. "Practice 1 / 4".
  final String position;
  final PracticePathLevel level;

  /// The practice to finish first.
  final String? previousTitle;

  /// Add by hand, or correct the numbers.
  final ValueChanged<PracticeEntry> onEntry;
  final VoidCallback onLocked;

  /// Once the practice is done.
  final VoidCallback onFold;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = level.count;
    final tone = pathGlass(context);
    final previousTitle = this.previousTitle;

    final String status;
    if (!level.isOpen && previousTitle != null) {
      status = l10n.practice_path_opens_after(previousTitle);
    } else if (count.isStarted) {
      status = l10n.refuge_total(
        practiceNumber(context, count.total),
        practiceNumber(context, count.goal),
      );
    } else {
      status = l10n.practice_path_ready;
    }

    final words = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 2,
        children: [
          Text(
            position,
            style: TextStyle(
              fontSize: 12,
              color:
                  level.isOpen
                      ? practiceAccent(context, gold: true)
                      : tone.softInk,
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              title,
              style: fourThoughtsTitleStyle(context, size: 19, color: tone.ink),
            ),
          ),
          Text(status, style: TextStyle(fontSize: 13, color: tone.softInk)),
        ],
      ),
    );

    final Widget? side;
    if (!level.isOpen) {
      side = IconButton(
        onPressed: onLocked,
        tooltip: l10n.practice_path_open_now,
        padding: EdgeInsets.zero,
        icon: Icon(AppAssets.lock, size: 20, color: tone.softInk),
      );
    } else if (count.isStarted) {
      side = PopupMenuButton<PracticeEntry>(
        tooltip: l10n.practice_path_more,
        padding: EdgeInsets.zero,
        icon: Icon(AppAssets.plus, size: 22, color: tone.ink),
        position: PopupMenuPosition.under,
        color: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onSelected: onEntry,
        itemBuilder:
            (_) => [
              PopupMenuItem(
                value: PracticeEntry.addByHand,
                child: Text(l10n.refuge_add_by_hand),
              ),
              PopupMenuItem(value: PracticeEntry.edit, child: Text(l10n.edit)),
            ],
      );
    } else {
      side = null;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: PracticePathGlass(
        isFaint: !level.isOpen,
        child: Row(
          children: [
            Expanded(
              child:
                  level.isDone
                      ? Semantics(
                        button: true,
                        expanded: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onFold,
                          child: words,
                        ),
                      )
                      : words,
            ),
            if (side != null)
              Container(
                width: _knobSize,
                height: _knobSize,
                margin: const EdgeInsetsDirectional.only(end: 14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tone.knob,
                  border: Border.all(color: tone.knobEdge),
                ),
                child: side,
              ),
          ],
        ),
      ),
    );
  }

  static const _knobSize = 44.0;
}

/// A practice that is done, as a line. A tap shows its steps again.
class PracticePathDone extends StatelessWidget {
  const PracticePathDone({
    super.key,
    required this.title,
    required this.picture,
    required this.total,
    required this.onOpen,
  });

  final String title;
  final Widget Function(double size) picture;
  final int total;
  final VoidCallback onOpen;

  static const _pictureSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final tone = pathGlass(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Semantics(
        button: true,
        expanded: false,
        child: GestureDetector(
          onTap: onOpen,
          child: PracticePathGlass(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                spacing: 12,
                children: [
                  SizedBox.square(
                    dimension: _pictureSize,
                    child: ClipOval(child: picture(_pictureSize)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: fourThoughtsTitleStyle(
                            context,
                            size: 16,
                            color: tone.ink,
                          ),
                        ),
                        Text(
                          context.l10n.practice_path_completed(
                            practiceNumber(context, total),
                          ),
                          style: TextStyle(fontSize: 13, color: tone.softInk),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: pathGold.face.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      context.l10n.done,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: practiceAccent(context, gold: true),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
