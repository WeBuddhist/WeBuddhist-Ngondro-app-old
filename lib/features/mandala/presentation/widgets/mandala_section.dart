import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/mandala/presentation/providers/mandala_providers.dart';
import 'package:flutter_pecha/features/mandala/presentation/widgets/mandala_plate.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_section.dart';

/// The mandala offering on Home.
class MandalaSection extends StatelessWidget {
  const MandalaSection({super.key, this.isOpen = true, this.onOpen});

  /// As in [PracticeCountSection].
  final bool isOpen;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => PracticeCountSection(
    title: context.l10n.mandala_title,
    picture: (_) => const MandalaPlate(),
    provider: mandalaCountProvider,
    routeName: 'home-mandala',
    isOpen: isOpen,
    onOpen: onOpen,
  );
}
