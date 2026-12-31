import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/bodhicitta/presentation/providers/bodhicitta_providers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_section.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_picture.dart';

/// Bodhicitta on Home.
class BodhicittaSection extends StatelessWidget {
  const BodhicittaSection({super.key, this.isOpen = true, this.onOpen});

  /// As in [PracticeCountSection].
  final bool isOpen;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => PracticeCountSection(
    title: context.l10n.bodhicitta_title,
    picture: (_) => const RefugePicture(asset: Brand.fourThoughtsImage),
    provider: bodhicittaCountProvider,
    routeName: 'home-bodhicitta',
    isOpen: isOpen,
    onOpen: onOpen,
  );
}
