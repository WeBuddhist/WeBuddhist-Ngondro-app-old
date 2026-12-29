import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';

/// One page of a practice: [trailing] at the top right, [child],
/// which scrolls when it doesn't fit, and [footer], always in view.
class FourThoughtsPage extends StatelessWidget {
  const FourThoughtsPage({
    super.key,
    required this.color,
    required this.child,
    this.header,
    this.sidePadding = 20,
    this.leading,
    this.middle,
    this.trailing = const FourThoughtsSoundButton.screen(),
    this.footer,
    this.alignment = Alignment.center,
    this.scrolls = true,
    this.fills = false,
    this.scrollKey,
  });

  final Color color;
  final Widget child;

  /// In place of [leading], [middle] and [trailing].
  final Widget? header;
  final double sidePadding;
  final Widget? leading;
  final Widget? middle;

  /// The speaker button, unless another takes its place.
  final Widget trailing;
  final Widget? footer;
  final Alignment alignment;

  /// False for a [child] that fits itself to the space.
  final bool scrolls;

  /// Gives [child] the whole height to share out, and scrolls only when that is
  /// less than its smallest.
  final bool fills;

  /// A new one starts [child] at the top again.
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final onDark =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: color,
        child: SafeArea(
          minimum: const EdgeInsets.only(top: 12, bottom: 20),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  height: 48,
                  child:
                      header ??
                      Row(
                        spacing: 8,
                        children: [
                          if (leading case final leading?) leading,
                          Expanded(child: middle ?? const SizedBox.shrink()),
                          trailing,
                        ],
                      ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, space) {
                    if (!scrolls) return child;
                    final padding = EdgeInsets.symmetric(
                      horizontal: sidePadding,
                      vertical: fills ? 6 : 16,
                    );
                    return Align(
                      alignment: alignment,
                      child: SingleChildScrollView(
                        key: scrollKey,
                        padding: padding,
                        child:
                            fills
                                ? ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight:
                                        space.maxHeight - padding.vertical,
                                  ),
                                  child: IntrinsicHeight(child: child),
                                )
                                : child,
                      ),
                    );
                  },
                ),
              ),
              if (footer case final footer?)
                Padding(
                  padding: EdgeInsets.fromLTRB(sidePadding, 8, sidePadding, 0),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
