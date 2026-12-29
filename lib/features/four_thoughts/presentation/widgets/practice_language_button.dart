import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/practice_language_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// At the top right of a practice page: the languages its text can be shown in.
class PracticeLanguageButton extends ConsumerWidget {
  const PracticeLanguageButton({
    super.key,
    required this.style,
    required this.iconSize,
  });

  /// As the other buttons at the top of the page.
  final ButtonStyle style;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final inEnglish = ref.watch(practiceInEnglishProvider);
    return PopupMenuButton<bool>(
      tooltip: l10n.language,
      icon: Icon(AppAssets.language, size: iconSize),
      style: style,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected:
          (english) => ref
              .read(practiceInEnglishProvider.notifier)
              .choose(english: english),
      itemBuilder:
          (_) => [
            CheckedPopupMenuItem(
              value: false,
              checked: !inEnglish,
              child: Text(l10n.tibetan),
            ),
            CheckedPopupMenuItem(
              value: true,
              checked: inEnglish,
              child: Text(l10n.english),
            ),
          ],
    );
  }
}
