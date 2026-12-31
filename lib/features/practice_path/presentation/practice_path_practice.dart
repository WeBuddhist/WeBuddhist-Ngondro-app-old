import 'package:flutter/widgets.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/providers/bodhicitta_providers.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/providers/guru_yoga_providers.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_picture.dart';
import 'package:flutter_pecha/features/mandala/presentation/providers/mandala_providers.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_plate.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/refuge/presentation/providers/refuge_count_provider.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_picture.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/providers/vajrasattva_count_provider.dart';
import 'package:flutter_pecha/features/vajrasattva/presentation/widgets/vajrasattva_moon.dart';

/// A counted practice as the path shows it, in the order they are practised.
enum PracticePathPractice {
  refuge(BrandFeature.refuge, 'home-refuge'),
  bodhicitta(BrandFeature.bodhicitta, 'home-bodhicitta'),
  mandala(BrandFeature.mandala, 'home-mandala'),
  vajrasattva(BrandFeature.vajrasattva, 'home-vajrasattva'),
  guruYoga(BrandFeature.guruYoga, 'home-guru-yoga');

  const PracticePathPractice(this.feature, this.routeName);

  /// Those this app has.
  static final enabled = [
    for (final practice in values)
      if (Brand.isEnabled(practice.feature)) practice,
  ];

  final BrandFeature feature;
  final String routeName;

  PracticeCountProvider get provider => switch (this) {
    refuge => refugeCountProvider,
    bodhicitta => bodhicittaCountProvider,
    mandala => mandalaCountProvider,
    vajrasattva => vajrasattvaCountProvider,
    guruYoga => guruYogaCountProvider,
  };

  String title(BuildContext context) => switch (this) {
    refuge => context.l10n.refuge_title,
    bodhicitta => context.l10n.bodhicitta_title,
    mandala => context.l10n.mandala_title,
    vajrasattva => context.l10n.vajrasattva_title,
    guruYoga => context.l10n.guru_yoga_title,
  };

  Widget picture(double size) => switch (this) {
    refuge || bodhicitta => const RefugePicture(asset: Brand.fourThoughtsImage),
    mandala => const MandalaPlate(),
    vajrasattva => VajrasattvaMoon(size: size),
    guruYoga => const GuruYogaPicture(),
  };
}
