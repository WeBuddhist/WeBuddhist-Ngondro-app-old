import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/config/router/app_routes.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/providers/practice_count_notifier.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_forms.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// What the screen of every counted practice does the same way.
mixin PracticeCounting<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  PracticeCountProvider get countProvider;

  PracticeCountNotifier get counter => ref.read(countProvider.notifier);

  /// Call it while building. Null until the count is read.
  PracticeCount? watchCount() {
    // Watched, so that it is loaded in time and rings on over other pages.
    unawaited(ref.watch(fourThoughtsBellProvider).init());
    return ref.watch(countProvider)?.at(ref.watch(fourThoughtsClockProvider)());
  }

  /// Opened by a link, there is no page below to go back to.
  void close() => context.canPop() ? context.pop() : context.go(AppRoutes.home);

  /// One, or a whole mala: a small vibration, and a bell when a mala is full.
  void countOne([int amount = 1]) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final count = counter.add(amount);
    if (count == null) return;
    if (count.malas > (count.today - amount) ~/ PracticeCount.mala) {
      unawaited(HapticFeedback.heavyImpact());
      unawaited(ref.read(fourThoughtsBellProvider).play());
    } else {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  /// The page for correcting the numbers, opened from Home.
  Widget buildEdit(PracticeCount count) => PracticeEdit(
    count: count,
    onSave: ({required today, required total, required goal}) {
      counter.correct(today: today, total: total, goal: goal);
      close();
    },
    onClose: close,
  );

  void addByHand(int amount) {
    final l10n = context.l10n;
    final counter = this.counter;
    final added = counter.add(amount);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.refuge_added(practiceNumber(context, amount))),
          duration: const Duration(seconds: 5),
          // Another one counted meanwhile must not be the one taken back.
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => counter.undoIfStill(added),
          ),
        ),
      );
  }
}
