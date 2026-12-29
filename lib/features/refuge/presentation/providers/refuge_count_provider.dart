import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/hands_free_settings_provider.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';

final refugeCountProvider = practiceCountProvider(StorageKeys.refugeCount);

final refugeHandsFreeProvider = handsFreeSettingsProvider(
  StorageKeys.refugeHandsFree,
);
