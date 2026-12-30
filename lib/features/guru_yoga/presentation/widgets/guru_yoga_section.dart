import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/providers/guru_yoga_providers.dart';
import 'package:flutter_pecha/features/guru_yoga/presentation/widgets/guru_yoga_picture.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_section.dart';

/// Guru yoga on Home.
class GuruYogaSection extends StatelessWidget {
  const GuruYogaSection({super.key, this.isOpen = true, this.onOpen});

  /// As in [PracticeCountSection].
  final bool isOpen;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => PracticeCountSection(
    title: context.l10n.guru_yoga_title,
    picture: (_) => const GuruYogaPicture(),
    provider: guruYogaCountProvider,
    routeName: 'home-guru-yoga',
    isOpen: isOpen,
    onOpen: onOpen,
  );
}
