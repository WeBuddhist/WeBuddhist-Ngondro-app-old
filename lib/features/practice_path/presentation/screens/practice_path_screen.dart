import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/practice_entry.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_path/domain/practice_path.dart';
import 'package:flutter_pecha/features/practice_path/presentation/practice_path_practice.dart';
import 'package:flutter_pecha/features/practice_path/presentation/providers/practice_path_providers.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_glass.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_header.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_locked_sheet.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_trail.dart';
import 'package:flutter_pecha/shared/widgets/appBottomNavBar/floating_bottom_nav_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The Practice tab as a path: the counted practices one after the other, each
/// in steps. Finishing one opens the next.
class PracticePathScreen extends ConsumerStatefulWidget {
  const PracticePathScreen({super.key, this.practices});

  /// Those this app has, when null.
  final List<PracticePathPractice>? practices;

  @override
  ConsumerState<PracticePathScreen> createState() => _PracticePathScreenState();
}

class _PracticePathScreenState extends ConsumerState<PracticePathScreen> {
  late final AppLifecycleListener _lifecycle;
  final _scroll = ScrollController();
  final _bubble = GlobalKey();

  /// The step whose bubble is open: one at a time.
  (PracticePathPractice, int)? _shown;

  /// Practices that are done, with their steps shown again.
  final _unfolded = <PracticePathPractice>{};

  @override
  void initState() {
    super.initState();
    // It may be another day by the time they come back.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _open(PracticePathPractice practice, PracticeEntry entry) {
    setState(() => _shown = null);
    unawaited(
      context.pushNamed(practice.routeName, queryParameters: entry.query),
    );
  }

  void _show(PracticePathPractice practice, int? step) {
    final shown = step == null ? null : (practice, step);
    setState(() => _shown = shown == _shown ? null : shown);
    if (_shown != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealBubble());
    }
  }

  /// The tabs may float over it.
  void _revealBubble() {
    final box = _bubble.currentContext?.findRenderObject();
    if (!mounted || box is! RenderBox || !_scroll.hasClients) return;
    final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    final media = MediaQuery.of(context);
    final hidden = bottom - (media.size.height - media.padding.bottom);
    if (hidden <= 0) return;
    final target = _scroll.offset + hidden;
    if (media.disableAnimations) {
      _scroll.jumpTo(target);
    } else {
      unawaited(
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  Future<void> _askToOpen(
    PracticePathPractice practice, {
    required String previousTitle,
  }) async {
    setState(() => _shown = null);
    final opens = await showPracticePathLockedSheet(
      context,
      title: practice.title(context),
      previousTitle: previousTitle,
    );
    if (!opens || !mounted) return;
    ref
        .read(practicePathOpenedProvider.notifier)
        .choose({..._openedNames, practice.name}.join(','));
  }

  Set<String> get _openedNames =>
      ref
          .read(practicePathOpenedProvider)
          .split(',')
          .where((name) => name.isNotEmpty)
          .toSet();

  @override
  Widget build(BuildContext context) {
    final practices = widget.practices ?? PracticePathPractice.enabled;
    final now = ref.watch(fourThoughtsClockProvider)();
    final counts = [
      for (final practice in practices) ref.watch(practice.provider)?.at(now),
    ];
    ref.watch(practicePathOpenedProvider);
    final openedNames = _openedNames;
    // They are read from the phone at once, or a moment later.
    if (counts.contains(null)) return const Scaffold();
    final levels = practicePathLevels(
      counts.cast<PracticeCount>(),
      openedEarly: {
        for (final (index, practice) in practices.indexed)
          if (openedNames.contains(practice.name)) index,
      },
    );

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: PracticePathBackground()),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              controller: _scroll,
              slivers: [
                for (final (index, practice) in practices.indexed)
                  _buildPractice(
                    practice,
                    levels[index],
                    index: index,
                    count: practices.length,
                    previousTitle:
                        index == 0 ? null : practices[index - 1].title(context),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(height: 24 + floatingNavSpace(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPractice(
    PracticePathPractice practice,
    PracticePathLevel level, {
    required int index,
    required int count,
    required String? previousTitle,
  }) {
    final l10n = context.l10n;
    if (level.isDone && !_unfolded.contains(practice)) {
      return SliverToBoxAdapter(
        child: PracticePathDone(
          title: practice.title(context),
          picture: practice.picture,
          total: level.count.total,
          onOpen: () => setState(() => _unfolded.add(practice)),
        ),
      );
    }

    void askToOpen() =>
        _askToOpen(practice, previousTitle: previousTitle ?? '');
    final shown = _shown;
    return SliverMainAxisGroup(
      slivers: [
        PinnedHeaderSliver(
          child: PracticePathHeader(
            title: practice.title(context),
            position: l10n.practice_path_number(
              practiceNumber(context, index + 1),
              practiceNumber(context, count),
            ),
            level: level,
            previousTitle: previousTitle,
            onEntry: (entry) => _open(practice, entry),
            onLocked: askToOpen,
            onFold:
                () => setState(() {
                  _shown = null;
                  _unfolded.remove(practice);
                }),
          ),
        ),
        SliverToBoxAdapter(
          child: PracticePathTrail(
            level: level,
            picture: practice.picture,
            bendsRight: index.isOdd,
            closedHint: l10n.practice_path_opens_after(previousTitle ?? ''),
            shownStep: shown?.$1 == practice ? shown?.$2 : null,
            bubbleKey: _bubble,
            onStep: (step) => _show(practice, step),
            onLocked: askToOpen,
            onEntry: (entry) => _open(practice, entry),
          ),
        ),
      ],
    );
  }
}
