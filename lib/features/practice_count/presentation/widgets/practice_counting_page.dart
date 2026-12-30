import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';

/// [cards], with what is recited, and below them a large place to tap after each
/// one.
class PracticeCountingPage extends StatelessWidget {
  const PracticeCountingPage({
    super.key,
    required this.title,
    required this.count,
    this.hint = '',
    this.face,
    required this.countLabel,
    required this.cards,
    required this.onCount,
    required this.onUndo,
    required this.onAddByHand,
    required this.onFinish,
    required this.onLeave,
  });

  final String title;
  final PracticeCount count;
  final String hint;

  /// On the place to tap, a light card then. The number and [hint] on maroon,
  /// when null.
  final Widget? face;

  /// For screen readers: what a tap counts, and today's number.
  final String countLabel;
  final List<Widget> cards;
  final VoidCallback onCount;
  final VoidCallback onUndo;
  final VoidCallback onAddByHand;
  final VoidCallback onFinish;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PracticePage(
      title: title,
      wayOut: PracticeWayOut.leave,
      onOut: onLeave,
      fills: true,
      hasLanguages: true,
      trailing: TextButton(
        onPressed: count.additions.isEmpty ? null : onUndo,
        style: practiceTopButtonStyle(context),
        child: Text(
          l10n.undo,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      footer: PracticeButtons(
        quietLabel: l10n.refuge_add_by_hand,
        onQuiet: onAddByHand,
        label: l10n.refuge_finish,
        onPressed: onFinish,
      ),
      child: Column(
        spacing: 12,
        children: [
          ...cards,
          Expanded(
            child: _CountButton(
              count,
              hint: hint,
              face: face,
              label: countLabel,
              onTap: onCount,
            ),
          ),
        ],
      ),
    );
  }
}

/// [child] on one large card, where a tap anywhere counts.
class PracticeTapAnywherePage extends StatelessWidget {
  const PracticeTapAnywherePage({
    super.key,
    required this.title,
    required this.count,
    required this.countLabel,
    required this.child,
    required this.onCount,
    required this.onClose,
    this.caption,
    this.color,
    this.hasLanguages = false,
  });

  final String title;
  final PracticeCount count;
  final String countLabel;
  final Widget child;

  /// Above the number.
  final Widget? caption;

  /// Behind [child]; the theme's, when null.
  final Color? color;
  final bool hasLanguages;
  final VoidCallback onCount;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PracticePage(
      title: title,
      wayOut: PracticeWayOut.close,
      onOut: onClose,
      scrolls: false,
      hasLanguages: hasLanguages,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          PracticePage.sidePadding,
          6,
          PracticePage.sidePadding,
          0,
        ),
        child: Semantics(
          button: true,
          label: countLabel,
          excludeSemantics: true,
          onTap: onCount,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCount,
            child: PracticeCard(
              color: color,
              child: Column(
                children: [
                  Expanded(child: Center(child: child)),
                  Container(
                    width: double.infinity,
                    color: fourThoughtsMaroon,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          if (caption case final caption?) caption,
                          Text(
                            practiceNumber(context, count.today),
                            style: fourThoughtsTitleStyle(context, size: 60),
                          ),
                          _Hint(
                            _malasDone(context, count) ??
                                l10n.refuge_tap_anywhere,
                          ),
                        ],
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

/// How far the current mala has come, around [picture].
class PracticeMala extends StatelessWidget {
  const PracticeMala(
    this.count, {
    super.key,
    required this.size,
    required this.picture,
    this.trailing,
  });

  final PracticeCount count;
  final double size;

  /// Given its size.
  final Widget Function(double size) picture;

  /// Beside the words; made smaller when it doesn't fit.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = Theme.of(context).colorScheme.onSurface;
    return Row(
      spacing: 14,
      children: [
        PracticeRing(
          size: size,
          progress: count.malaProgress,
          child: picture(PracticeRing.pictureSize(size)),
        ),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                l10n.refuge_total(
                  practiceNumber(
                    context,
                    (count.malaProgress * PracticeCount.mala).round(),
                  ),
                  practiceNumber(context, PracticeCount.mala),
                ),
                style: fourThoughtsTitleStyle(context, size: 18, color: ink),
              ),
              Text(
                l10n.refuge_bell_at_mala,
                style: TextStyle(
                  fontSize: 14,
                  color: ink.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        if (trailing case final trailing?)
          Flexible(
            flex: 3,
            child: FittedBox(fit: BoxFit.scaleDown, child: trailing),
          ),
      ],
    );
  }
}

/// Said right after every 108th one of the day.
String? _malasDone(BuildContext context, PracticeCount count) =>
    count.isMalaFull ? context.l10n.refuge_malas_done(count.malas) : null;

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: fourThoughtsGold,
    ),
  );
}

class _CountButton extends StatelessWidget {
  const _CountButton(
    this.count, {
    required this.hint,
    required this.face,
    required this.label,
    required this.onTap,
  });

  final PracticeCount count;
  final String hint;
  final Widget? face;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = practiceNumber(context, count.today);
    if (face case final face?) {
      return Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: PracticeCard(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(16), child: face),
            ),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fourThoughtsMaroon,
        borderRadius: BorderRadius.circular(PracticeCard.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: double.infinity,
              minHeight: 160,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      today,
                      style: fourThoughtsTitleStyle(context, size: 80),
                    ),
                  ),
                  Text(
                    l10n.refuge_count_line(
                      practiceNumber(context, count.total),
                      practiceNumber(context, count.goal),
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: fourThoughtsSecondaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Hint(_malasDone(context, count) ?? hint),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
