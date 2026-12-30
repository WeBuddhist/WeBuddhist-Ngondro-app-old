import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/practice_count/presentation/services/practice_voice.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// A speed as the app's language writes it, e.g. 1.25×.
String practiceSpeed(BuildContext context, double speed) {
  final locale = Localizations.localeOf(context).toString();
  return context.l10n.practice_voice_speed_value(
    NumberFormat.decimalPattern(
      NumberFormat.localeExists(locale) ? locale : 'en',
    ).format(speed),
  );
}

/// A speaker that turns the voice off and on. While it is on, its speed is
/// beside it; a tap there shows the others, to choose from.
class PracticeVoiceControl extends ConsumerStatefulWidget {
  const PracticeVoiceControl(this.settings, {super.key});

  final PracticeVoiceSettings settings;

  @override
  ConsumerState<PracticeVoiceControl> createState() =>
      _PracticeVoiceControlState();
}

class _PracticeVoiceControlState extends ConsumerState<PracticeVoiceControl> {
  bool _choosing = false;

  static const _height = 40.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = widget.settings;
    final isOn = ref.watch(settings.isOn);
    final speed = ref.watch(settings.speed);
    final accent = practiceAccent(context, gold: true);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(11),
    );

    Widget speedButton(double value) {
      final text = practiceSpeed(context, value);
      final isChosen = _choosing && value == speed;
      return Semantics(
        selected: _choosing ? isChosen : null,
        child: TextButton(
          onPressed: () {
            if (_choosing) ref.read(settings.speed.notifier).choose(value);
            setState(() => _choosing = !_choosing);
          },
          style: TextButton.styleFrom(
            foregroundColor: accent,
            backgroundColor: isChosen ? accent.withValues(alpha: 0.18) : null,
            minimumSize: const Size(48, _height),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: shape,
          ),
          child: Text(
            text,
            semanticsLabel: '${l10n.practice_voice_speed} $text',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: accent.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () {
                ref.read(settings.isOn.notifier).choose(!isOn);
                setState(() => _choosing = false);
              },
              tooltip: isOn ? l10n.practice_voice_off : l10n.practice_voice_on,
              icon: Icon(
                isOn
                    ? AppAssets.speakerSimpleHigh
                    : AppAssets.speakerSimpleSlash,
                size: 20,
              ),
              style: IconButton.styleFrom(
                foregroundColor: accent,
                fixedSize: const Size(46, _height),
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: shape,
              ),
            ),
            if (isOn)
              if (_choosing)
                for (final value in PracticeVoiceSettings.speeds)
                  speedButton(value)
              else
                speedButton(speed),
          ],
        ),
      ),
    );
  }
}
