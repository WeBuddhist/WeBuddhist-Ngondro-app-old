import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a practice calls the two parts of its rounds.
class HandsFreeWords {
  const HandsFreeWords({
    this.intro,
    this.recite,
    this.reciteHint,
    required this.act,
    required this.actHint,
    this.actNow,
    required this.soundHint,
  });

  /// Those for reciting a prayer, when null.
  final String? intro;
  final String? recite;
  final String? reciteHint;

  final String act;
  final String actHint;

  /// While it is time for it; [act], when null.
  final String? actNow;

  /// What the bell and the click mean.
  final String soundHint;
}

/// What is heard, the time for each part of a round and when to stop. Chanting can't be
/// chosen until there is a recording of the prayer.
class HandsFreeSetup extends ConsumerWidget {
  const HandsFreeSetup({
    super.key,
    required this.words,
    required this.settings,
    required this.onStart,
    required this.onBack,
  });

  final HandsFreeWords words;
  final HandsFreeSettingsProvider settings;
  final VoidCallback onStart;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(this.settings);
    final notifier = ref.read(this.settings.notifier);
    final softer = Theme.of(
      context,
    ).colorScheme.onSurface.withValues(alpha: 0.7);
    return PracticePage(
      title: l10n.hands_free,
      onOut: onBack,
      footer: Column(
        spacing: 10,
        children: [
          Text(
            settings.target == 0
                ? l10n.hands_free_one_takes(settings.round)
                : l10n.hands_free_all_take(
                  practiceNumber(context, settings.target),
                  settings.minutes,
                ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          FourThoughtsButton.card(
            label: l10n.hands_free_start,
            onPressed: onStart,
          ),
        ],
      ),
      child: Column(
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Text(
              words.intro ?? l10n.hands_free_intro,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: softer),
            ),
          ),
          PracticeCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                _Title(l10n.hands_free_sound),
                _Choices(
                  labels: [l10n.hands_free_chanting, l10n.hands_free_bell],
                  selected: 1,
                  onSelected: const [null, null],
                ),
                Text(
                  '${words.soundHint} ${l10n.hands_free_chanting_soon}',
                  style: TextStyle(fontSize: 13, color: softer),
                ),
              ],
            ),
          ),
          PracticeCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 14,
              children: [
                HandsFreeTimeRow(
                  title: words.recite ?? l10n.hands_free_recite,
                  hint: words.reciteHint ?? l10n.hands_free_recite_hint,
                  seconds: settings.recite,
                  onChanged:
                      (seconds) =>
                          notifier.set(settings.copyWith(recite: seconds)),
                ),
                HandsFreeTimeRow(
                  title: words.act,
                  hint: words.actHint,
                  seconds: settings.act,
                  onChanged:
                      (seconds) =>
                          notifier.set(settings.copyWith(act: seconds)),
                ),
              ],
            ),
          ),
          PracticeCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                _Title(l10n.hands_free_stop_after),
                _Choices(
                  labels: [
                    for (final target in HandsFreeSettings.targets)
                      target == 0
                          ? l10n.hands_free_no_end
                          : practiceNumber(context, target),
                  ],
                  selected: HandsFreeSettings.targets.indexOf(settings.target),
                  onSelected: [
                    for (final target in HandsFreeSettings.targets)
                      () => notifier.set(settings.copyWith(target: target)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );
}

/// One of a few, side by side. Without an action one can't be chosen; it is
/// faded when it isn't the one selected.
class _Choices extends StatelessWidget {
  const _Choices({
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

/// The time for one part of a round, with less and more.
class HandsFreeTimeRow extends StatelessWidget {
  const HandsFreeTimeRow({
    super.key,
    required this.title,
    this.hint,
    required this.seconds,
    required this.onChanged,
  });

  final String title;
  final String? hint;
  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HandsFreeStepRow(
      title: title,
      hint: hint,
      value: l10n.hands_free_seconds(seconds),
      lessLabel: l10n.hands_free_less_time(title),
      moreLabel: l10n.hands_free_more_time(title),
      onLess:
          seconds > HandsFreeSettings.minSeconds
              ? () => onChanged(seconds - HandsFreeSettings.step)
              : null,
      onMore:
          seconds < HandsFreeSettings.maxSeconds
              ? () => onChanged(seconds + HandsFreeSettings.step)
              : null,
    );
  }
}

/// A number between a minus and a plus, in the colours around it.
class HandsFreeStepRow extends StatelessWidget {
  const HandsFreeStepRow({
    super.key,
    required this.title,
    this.hint,
    required this.value,
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
  });

  final String title;
  final String? hint;
  final String value;

  /// For screen readers.
  final String lessLabel;
  final String moreLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final ink =
        DefaultTextStyle.of(context).style.color ??
        Theme.of(context).colorScheme.onSurface;
    Widget button(IconData icon, String label, VoidCallback? onPressed) =>
        IconButton(
          onPressed: onPressed,
          tooltip: label,
          icon: Icon(icon, size: 18),
          style: IconButton.styleFrom(
            foregroundColor: ink,
            disabledForegroundColor: ink.withValues(alpha: 0.35),
            side: BorderSide(color: ink.withValues(alpha: 0.25)),
            fixedSize: const Size.square(40),
          ),
        );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              _Title(title),
              if (hint case final hint?)
                Text(
                  hint,
                  style: TextStyle(
                    fontSize: 13,
                    color: ink.withValues(alpha: 0.75),
                  ),
                ),
            ],
          ),
        ),
        button(AppAssets.minus, lessLabel, onLess),
        SizedBox(
          width: 60,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: fourThoughtsTitleStyle(context, size: 22, color: ink),
            ),
          ),
        ),
        button(AppAssets.plus, moreLabel, onMore),
      ],
    );
  }
}
