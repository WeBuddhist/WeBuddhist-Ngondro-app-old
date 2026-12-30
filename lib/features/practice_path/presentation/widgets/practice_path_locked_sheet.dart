import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

/// On a practice that is still closed: what comes first, and a way in for
/// those whose teacher has given it to them already. True to open it.
Future<bool> showPracticePathLockedSheet(
  BuildContext context, {
  required String title,
  required String previousTitle,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      // Above the tabs.
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (_) => _LockedSheet(title: title, previousTitle: previousTitle),
    ) ??
    false;

class _LockedSheet extends StatelessWidget {
  const _LockedSheet({required this.title, required this.previousTitle});

  final String title;
  final String previousTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final tone = pathPale(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: tone.face,
              child: Icon(AppAssets.lock, size: 22, color: tone.softInk),
            ),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: fourThoughtsTitleStyle(
                  context,
                  size: 21,
                  color: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.practice_path_locked_message(previousTitle),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: colors.onSurface.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 20),
            PracticeButtons(
              quietLabel: l10n.practice_path_open_now,
              onQuiet: () => Navigator.of(context).pop(true),
              label: l10n.practice_path_not_yet,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
