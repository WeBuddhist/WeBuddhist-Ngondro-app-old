import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/practice_language_button.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';

/// The button at the top left of a [PracticePage].
enum PracticeWayOut {
  /// To the page before.
  back,

  /// Out of the practice.
  leave,

  /// Of something opened over the page.
  close,
}

/// A page of a counted practice: cards on the app's own ground.
class PracticePage extends StatelessWidget {
  const PracticePage({
    super.key,
    required this.title,
    required this.child,
    this.wayOut = PracticeWayOut.back,
    this.onOut,
    this.trailing,
    this.hasLanguages = false,
    this.footer,
    this.scrolls = true,
    this.fills = false,
  });

  final String title;
  final Widget child;
  final PracticeWayOut wayOut;

  /// Without it there is no button.
  final VoidCallback? onOut;
  final Widget? trailing;

  /// Its text comes in Tibetan and in English: adds the button to choose.
  final bool hasLanguages;
  final Widget? footer;

  /// As in [FourThoughtsPage].
  final bool scrolls;
  final bool fills;

  static const sidePadding = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final onOut = this.onOut;
    return FourThoughtsPage(
      color: theme.scaffoldBackgroundColor,
      alignment: Alignment.topCenter,
      sidePadding: sidePadding,
      scrolls: scrolls,
      fills: fills,
      footer: footer,
      header: NavigationToolbar(
        leading:
            onOut == null
                ? null
                : Center(
                  widthFactor: 1,
                  child: IconButton(
                    onPressed: onOut,
                    tooltip: switch (wayOut) {
                      PracticeWayOut.back => l10n.back,
                      PracticeWayOut.leave => l10n.four_thoughts_leave,
                      PracticeWayOut.close => l10n.close,
                    },
                    icon: Icon(
                      wayOut == PracticeWayOut.back
                          ? AppAssets.arrowLeft
                          : AppAssets.x,
                      size: 20,
                    ),
                    style: _roundStyle(context),
                  ),
                ),
        middle: Semantics(
          header: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        trailing:
            hasLanguages
                ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    if (trailing case final trailing?) trailing,
                    PracticeLanguageButton(
                      style: _roundStyle(context),
                      iconSize: 20,
                    ),
                  ],
                )
                : trailing,
      ),
      child: child,
    );
  }
}

ButtonStyle _roundStyle(BuildContext context) =>
    practiceTopButtonStyle(context).copyWith(
      fixedSize: const WidgetStatePropertyAll(Size.square(44)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    );

/// The buttons at the top of a [PracticePage]: small cards.
ButtonStyle practiceTopButtonStyle(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return TextButton.styleFrom(
    backgroundColor: colors.surfaceContainer,
    disabledBackgroundColor: colors.surfaceContainer,
    foregroundColor: practiceAccent(context),
    disabledForegroundColor: colors.onSurface.withValues(alpha: 0.4),
    minimumSize: const Size.square(44),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    shape: const StadiumBorder(),
    elevation: 2,
    shadowColor: fourThoughtsInk.withValues(alpha: 0.3),
  );
}

/// The two ways on at the foot of a page.
class PracticeButtons extends StatelessWidget {
  const PracticeButtons({
    super.key,
    required this.quietLabel,
    required this.onQuiet,
    required this.label,
    required this.onPressed,
  });

  final String quietLabel;
  final VoidCallback onQuiet;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: FourThoughtsButton.card(
          label: quietLabel,
          quiet: true,
          onPressed: onQuiet,
        ),
      ),
      Expanded(
        child: FourThoughtsButton.card(label: label, onPressed: onPressed),
      ),
    ],
  );
}

/// Words to tap: underlined where they change what a page shows, [quiet] beside
/// a button.
class PracticeTextLink extends StatelessWidget {
  const PracticeTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.quiet = false,
  });

  final String label;
  final VoidCallback onTap;

  /// For a card of another colour than the theme's.
  final Color? color;

  /// Smaller, and without the line.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? practiceAccent(context);
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: quiet ? 12 : 14,
          fontWeight: FontWeight.w500,
          decoration: quiet ? null : TextDecoration.underline,
          decorationColor: color,
        ),
      ),
    );
  }
}
