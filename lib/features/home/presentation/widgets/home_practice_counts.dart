import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/storage/storage_keys.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/widgets/bodhicitta_section.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_section.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_section.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/kept_choice_provider.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_section.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The one opened last, so that Home comes back with the practice people are
/// working on.
final homeOpenPracticeProvider = keptChoiceProvider<String>(
  StorageKeys.homeOpenPractice,
  usual: '',
);

/// The counted practices: one card open, the first until another is chosen, and
/// the others folded.
class HomePracticeCounts extends ConsumerWidget {
  const HomePracticeCounts({super.key, this.practices = enabled});

  /// In the order they are practised.
  static const enabled = [
    if (Brand.featureRefuge) BrandFeature.refuge,
    if (Brand.featureBodhicitta) BrandFeature.bodhicitta,
    if (Brand.featureMandala) BrandFeature.mandala,
    if (Brand.featureVajrasattva) BrandFeature.vajrasattva,
    if (Brand.featureGuruYoga) BrandFeature.guruYoga,
  ];

  /// The Practice tab has them instead when it is the path.
  static bool get isShown => !practicePathIsOn && enabled.isNotEmpty;

  final List<BrandFeature> practices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(homeOpenPracticeProvider);
    final open = practices.firstWhere(
      (practice) => practice.name == chosen,
      orElse: () => practices.first,
    );
    final isStill = MediaQuery.disableAnimationsOf(context);
    return Column(
      spacing: 12,
      children: [
        for (final practice in practices)
          AnimatedSize(
            duration:
                isStill ? Duration.zero : const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            // The cards have a shadow.
            clipBehavior: Clip.none,
            child: _build(
              practice,
              isOpen: practice == open,
              onOpen:
                  () => ref
                      .read(homeOpenPracticeProvider.notifier)
                      .choose(practice.name),
            ),
          ),
      ],
    );
  }

  Widget _build(
    BrandFeature practice, {
    required bool isOpen,
    required VoidCallback onOpen,
  }) => switch (practice) {
    BrandFeature.bodhicitta => BodhicittaSection(
      isOpen: isOpen,
      onOpen: onOpen,
    ),
    BrandFeature.vajrasattva => VajrasattvaSection(
      isOpen: isOpen,
      onOpen: onOpen,
    ),
    BrandFeature.mandala => MandalaSection(isOpen: isOpen, onOpen: onOpen),
    BrandFeature.guruYoga => GuruYogaSection(isOpen: isOpen, onOpen: onOpen),
    _ => RefugeSection(isOpen: isOpen, onOpen: onOpen),
  };
}
