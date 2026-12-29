import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/config/router/app_routes.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_ending.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_reflection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _Stage { reflection, dedication, counted }

/// The four thoughts as a guided practice: a recording for each thought,
/// then dedicate it, and see the day counted. Opened again on the same day, it
/// goes on after the last thought done.
class FourThoughtsScreen extends ConsumerStatefulWidget {
  const FourThoughtsScreen({
    super.key,
    this.imageAsset = Brand.fourThoughtsImage,
  });

  final String imageAsset;

  @override
  ConsumerState<FourThoughtsScreen> createState() => _FourThoughtsScreenState();
}

class _FourThoughtsScreenState extends ConsumerState<FourThoughtsScreen> {
  /// Thoughts done before the screen opened.
  late final int _done;
  late _Stage _stage;

  FourThoughtsPracticeNotifier get _practice =>
      ref.read(fourThoughtsPracticeProvider.notifier);

  @override
  void initState() {
    super.initState();
    _done =
        ref
            .read(fourThoughtsPracticeProvider)
            .at(ref.read(fourThoughtsClockProvider)())
            .done;
    _stage =
        _done < fourThoughts.length ? _Stage.reflection : _Stage.dedication;
  }

  void _show(_Stage stage) => setState(() => _stage = stage);

  /// Opened by a link, there is no page below to go back to.
  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    // Watched here, so that the last bell rings on into the dedication.
    final bell = ref.watch(fourThoughtsBellProvider);

    return Scaffold(
      body: switch (_stage) {
        _Stage.reflection => FourThoughtsReflection(
          firstThought: _done,
          recording: ref.watch(fourThoughtsRecordingProvider),
          audio: ref.watch(fourThoughtsAudioProvider),
          imageAsset: widget.imageAsset,
          bell: bell,
          onThoughtDone: _practice.setDone,
          onFinished: () => _show(_Stage.dedication),
          onLeave: _close,
        ),
        _Stage.dedication => FourThoughtsDedication(
          onFinish: () {
            _practice.finish();
            _show(_Stage.counted);
          },
        ),
        _Stage.counted => FourThoughtsCounted(onDone: _close),
      },
    );
  }
}
