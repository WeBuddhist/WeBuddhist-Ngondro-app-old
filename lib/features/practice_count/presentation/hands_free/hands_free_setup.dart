import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/services/practice_voice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_choices.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_voice_control.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a practice calls the two parts of its rounds.
class HandsFreeWords {
  const HandsFreeWords({
    this.intro,
    this.recite,
    this.reciteHint,
    this.reciting,
    this.act = '',
    this.actHint = '',
    this.actNow,
    this.roundsTitle,
    this.fewerRounds,
    this.moreRounds,
    this.roundsDone,
    this.pausedHint,
    required this.soundHint,
    this.voiceHint = '',
  });

  /// Those for reciting a prayer, when null.
  final String? intro;
  final String? recite;
  final String? reciteHint;

  /// While it is time for it; [recite], when null.
  final String? reciting;

  /// Not used when there is nothing to do after reciting.
  final String act;
  final String actHint;

  /// While it is time for it; [act], when null.
  final String? actNow;

  /// What a round is called; those for rounds, when null.
  final String? roundsTitle;
  final String? fewerRounds;
  final String? moreRounds;
  final String? roundsDone;
  final String? pausedHint;

  /// What the bell and the click mean.
  final String soundHint;

  /// What the bell means while the voice recites.
  final String voiceHint;
}

/// What is heard, the time for each part of a round and when to stop. Chanting
/// can't be chosen without a recording of the prayer; with it, its speed takes
/// the place of the time.
class HandsFreeSetup extends ConsumerWidget {
  const HandsFreeSetup({
    super.key,
    required this.words,
    required this.settings,
    this.voice,
    this.voiceTime,
    required this.onStart,
    required this.onBack,
  });

  final HandsFreeWords words;
  final HandsFreeSettingsProvider settings;

  /// Null without a recording.
  final PracticeVoiceSettings? voice;

  /// How long the voice takes for a round; null when it isn't heard.
  final Duration? voiceTime;
  final VoidCallback onStart;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(this.settings);
    final notifier = ref.read(this.settings.notifier);
    final limits = settings.limits;
    final voice = this.voice;
    final hasVoice = voiceTime != null;
    final mantraTime = voiceTime ?? Duration(seconds: settings.recite);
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
            settings.countsMantras
                ? l10n.guru_yoga_hands_free_takes(
                  max(
                    1,
                    (mantraTime.inMilliseconds *
                            _malaOr(settings.target) /
                            Duration.millisecondsPerMinute)
                        .round(),
                  ),
                  l10n.guru_yoga_malas(
                    _malaOr(settings.target) ~/ PracticeCount.mala,
                  ),
                )
                : settings.target == 0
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
                PracticeChoices(
                  labels: [l10n.hands_free_chanting, l10n.hands_free_bell],
                  selected: hasVoice ? 0 : 1,
                  onSelected: [
                    for (final isOn in [true, false])
                      voice == null
                          ? null
                          : () => ref.read(voice.isOn.notifier).choose(isOn),
                  ],
                ),
                Text(
                  voice == null
                      ? '${words.soundHint} ${l10n.hands_free_chanting_soon}'
                      : hasVoice
                      ? words.voiceHint
                      : words.soundHint,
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
                if (voice != null && hasVoice)
                  HandsFreeSpeedRow(voice, hint: l10n.practice_voice_speed_hint)
                else
                  HandsFreeTimeRow(
                    title: words.recite ?? l10n.hands_free_recite,
                    hint: words.reciteHint ?? l10n.hands_free_recite_hint,
                    seconds: settings.recite,
                    limits: limits,
                    onChanged:
                        (seconds) =>
                            notifier.set(settings.copyWith(recite: seconds)),
                  ),
                if (!settings.countsMantras)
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
                PracticeChoices(
                  labels: [
                    for (final target in limits.targets)
                      target == 0
                          ? l10n.hands_free_no_end
                          : settings.countsMantras
                          ? l10n.guru_yoga_malas(target ~/ PracticeCount.mala)
                          : practiceNumber(context, target),
                  ],
                  selected: limits.targets.indexOf(settings.target),
                  onSelected: [
                    for (final target in limits.targets)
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

/// One mala, when it goes on until it is stopped.
int _malaOr(int target) => target == 0 ? PracticeCount.mala : target;

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );
}

/// The time for one part of a round, with less and more.
class HandsFreeTimeRow extends StatelessWidget {
  const HandsFreeTimeRow({
    super.key,
    required this.title,
    this.hint,
    required this.seconds,
    this.limits = HandsFreeLimits.rounds,
    required this.onChanged,
  });

  final String title;
  final String? hint;
  final int seconds;
  final HandsFreeLimits limits;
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
          seconds > limits.minSeconds
              ? () => onChanged(seconds - limits.step)
              : null,
      onMore:
          seconds < limits.maxSeconds
              ? () => onChanged(seconds + limits.step)
              : null,
    );
  }
}

/// How fast the voice recites, with slower and faster.
class HandsFreeSpeedRow extends ConsumerWidget {
  const HandsFreeSpeedRow(this.voice, {super.key, this.hint});

  final PracticeVoiceSettings voice;
  final String? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const speeds = PracticeVoiceSettings.speeds;
    final speed = ref.watch(voice.speed);
    final notifier = ref.read(voice.speed.notifier);
    return HandsFreeStepRow(
      title: l10n.practice_voice_speed,
      hint: hint,
      value: practiceSpeed(context, speed),
      lessLabel: l10n.practice_voice_slower,
      moreLabel: l10n.practice_voice_faster,
      onLess:
          speed > speeds.first
              ? () => notifier.choose(speeds.lastWhere((s) => s < speed))
              : null,
      onMore:
          speed < speeds.last
              ? () => notifier.choose(speeds.firstWhere((s) => s > speed))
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
