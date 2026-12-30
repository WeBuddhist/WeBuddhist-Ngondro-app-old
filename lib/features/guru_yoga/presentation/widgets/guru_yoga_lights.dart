import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/guru_yoga/domain/guru_yoga_text.dart';

/// The white, red and blue light, each with its letter and the place it enters.
class GuruYogaLights extends StatelessWidget {
  const GuruYogaLights({super.key});

  static const _colors = [
    AppColors.surfaceWhite,
    Color(0xFFC4473B),
    Color(0xFF2F5C9E),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final places = [
      l10n.guru_yoga_forehead,
      l10n.guru_yoga_throat,
      l10n.guru_yoga_heart,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final (i, place) in places.indexed)
            Expanded(
              child: Column(
                spacing: 6,
                children: [
                  _Light(guruYogaLetters[i], color: _colors[i]),
                  Text(
                    place,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Light extends StatelessWidget {
  const _Light(this.letter, {required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isWhite = color == AppColors.surfaceWhite;
    return ExcludeSemantics(
      child: Container(
        width: 68,
        height: 68,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border:
                isWhite
                    ? Border.all(color: fourThoughtsLine.withValues(alpha: 0.5))
                    : null,
          ),
          // The same size whatever the phone's text size: it is a picture.
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: FittedBox(
              child: Text(
                letter,
                locale: const Locale('bo'),
                style: fourThoughtsTibetanStyle.copyWith(
                  color: isWhite ? fourThoughtsInk : AppColors.surfaceWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
