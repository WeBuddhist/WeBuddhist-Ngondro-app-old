import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/kept_choice_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/services/practice_voice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final guruYogaCountProvider = practiceCountProvider(StorageKeys.guruYogaCount);

final guruYogaHandsFreeProvider = handsFreeSettingsProvider(
  StorageKeys.guruYogaHandsFree,
  usual: const HandsFreeSettings.mantras(),
);

/// How many mantras one tap counts: 1, or a mala.
final guruYogaTapProvider = keptChoiceProvider<int>(
  StorageKeys.guruYogaTap,
  usual: PracticeCount.mala,
);

/// Recites the mantra once; null when the brand has no recording of it.
final guruYogaVoiceProvider = Provider.autoDispose<PracticeVoice?>((ref) {
  if (Brand.guruYogaAudio.isEmpty) return null;
  final voice = PracticeVoicePlayer(Brand.guruYogaAudio);
  ref.onDispose(voice.dispose);
  return voice;
});

/// On, at its own speed, until something else is chosen.
final guruYogaVoice = PracticeVoiceSettings(
  voice: guruYogaVoiceProvider,
  isOn: keptChoiceProvider<bool>(StorageKeys.guruYogaVoiceOn, usual: true),
  speed: keptChoiceProvider<double>(StorageKeys.guruYogaVoiceSpeed, usual: 1),
);
