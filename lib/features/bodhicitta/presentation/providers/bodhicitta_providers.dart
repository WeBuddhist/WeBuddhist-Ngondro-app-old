import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/practice_count/domain/hands_free_settings.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';

final bodhicittaCountProvider = practiceCountProvider(
  StorageKeys.bodhicittaCount,
);

final bodhicittaHandsFreeProvider = handsFreeSettingsProvider(
  StorageKeys.bodhicittaHandsFree,
  usual: const HandsFreeSettings.verses(),
);
