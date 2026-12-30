import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/kept_choice_provider.dart';

/// The practices people opened before the one ahead of them was done: the
/// names of their [BrandFeature]s, with commas between.
final practicePathOpenedProvider = keptChoiceProvider<String>(
  StorageKeys.practicePathOpened,
  usual: '',
);
