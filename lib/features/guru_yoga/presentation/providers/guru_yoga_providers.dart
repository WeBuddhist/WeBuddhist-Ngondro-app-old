import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/kept_choice_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';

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
