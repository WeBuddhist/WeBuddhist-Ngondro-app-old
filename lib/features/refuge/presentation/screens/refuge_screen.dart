import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/config/router/app_routes.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_count.dart';
import 'package:flutter_pecha/features/refuge/presentation/providers/refuge_count_provider.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_counting.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_ending.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_forms.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_numbers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _Stage { counting, wholeImage, addByHand, ending }

/// Refuge and prostrations: one tap for each round of the prayer said with a
/// prostration. The first time, it asks where to begin.
class RefugeScreen extends ConsumerStatefulWidget {
  const RefugeScreen({
    super.key,
    this.addsByHand = false,
    this.imageAsset = Brand.fourThoughtsImage,
  });

  /// Opened from Home only to add rounds by hand, and closes after that.
  final bool addsByHand;
  final String imageAsset;

  @override
  ConsumerState<RefugeScreen> createState() => _RefugeScreenState();
}

class _RefugeScreenState extends ConsumerState<RefugeScreen> {
  late _Stage _stage = widget.addsByHand ? _Stage.addByHand : _Stage.counting;

  RefugeCountNotifier get _counter => ref.read(refugeCountProvider.notifier);

  void _show(_Stage stage) => setState(() => _stage = stage);

  /// Opened by a link, there is no page below to go back to.
  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  void _start(int soFar, int goal) {
    _counter.start(soFar: soFar, goal: goal);
    _show(_Stage.counting);
  }

  void _countRound() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final count = _counter.add(1);
    if (count == null) return;
    if (count.isMalaFull) {
      unawaited(HapticFeedback.heavyImpact());
      unawaited(ref.read(fourThoughtsBellProvider).play());
    } else {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  void _addByHand(int rounds) {
    final l10n = context.l10n;
    final counter = _counter;
    final added = counter.add(rounds);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.refuge_added(refugeNumber(context, rounds))),
          duration: const Duration(seconds: 5),
          // Another round counted meanwhile must not be the one taken back.
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => counter.undoIfStill(added),
          ),
        ),
      );
    _leaveAddByHand();
  }

  void _leaveAddByHand() =>
      widget.addsByHand ? _close() : _show(_Stage.counting);

  void _finish(RefugeCount count) =>
      count.today > 0 ? _show(_Stage.ending) : _close();

  @override
  Widget build(BuildContext context) {
    final count = ref
        .watch(refugeCountProvider)
        ?.at(ref.watch(fourThoughtsClockProvider)());
    // Watched, so that it is loaded in time and rings on over other pages.
    unawaited(ref.watch(fourThoughtsBellProvider).init());

    final isStarted = count != null && count.isStarted;
    final closesOnBack =
        !isStarted ||
        _stage == _Stage.counting ||
        (_stage == _Stage.addByHand && widget.addsByHand);

    return PopScope(
      canPop: closesOnBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_Stage.counting);
      },
      child: Scaffold(
        body:
            count == null
                ? const ColoredBox(
                  color: fourThoughtsBackground,
                  child: SizedBox.expand(),
                )
                : isStarted
                ? _buildStage(count)
                : RefugeSetup(onStart: _start, onClose: _close),
      ),
    );
  }

  Widget _buildStage(RefugeCount count) => switch (_stage) {
    _Stage.counting || _Stage.wholeImage => RefugeCounting(
      count: count,
      imageAsset: widget.imageAsset,
      imageOpen: _stage == _Stage.wholeImage,
      onImageOpen: (open) => _show(open ? _Stage.wholeImage : _Stage.counting),
      onRound: _countRound,
      onUndo: _counter.undo,
      onAddByHand: () => _show(_Stage.addByHand),
      onFinish: () => _finish(count),
      onLeave: _close,
    ),
    _Stage.addByHand => RefugeAddByHand(
      count: count,
      onAdd: _addByHand,
      onClose: _leaveAddByHand,
    ),
    _Stage.ending => RefugeEnding(
      count: count,
      onDone: _close,
      onKeepCounting: () => _show(_Stage.counting),
    ),
  };
}
