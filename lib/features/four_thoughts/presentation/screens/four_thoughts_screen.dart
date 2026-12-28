import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/config/router/app_routes.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_sound_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_ending.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_reflection.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_time.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _Stage { time, reflection, dedication, counted }

/// The four thoughts as a guided practice: choose a time, stay with each
/// thought, dedicate it, and see the day counted. Opened again on the same
/// day, it goes on after the last thought done.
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

  /// Kept for [dispose], where `ref` no longer works.
  late final FourThoughtsSound _sound = ref.read(
    fourThoughtsSoundProvider.notifier,
  );

  FourThoughtsPracticeNotifier get _practice =>
      ref.read(fourThoughtsPracticeProvider.notifier);

  @override
  void initState() {
    super.initState();
    _sound.setScreenOpen(true);
    _done =
        ref
            .read(fourThoughtsPracticeProvider)
            .at(ref.read(fourThoughtsClockProvider)())
            .done;
    _stage = switch (_done) {
      0 => _Stage.time,
      < 4 => _Stage.reflection,
      _ => _Stage.dedication,
    };
  }

  @override
  void dispose() {
    _sound.setScreenOpen(false);
    super.dispose();
  }

  void _show(_Stage stage) => setState(() => _stage = stage);

  /// Opened by a link, there is no page below to go back to.
  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    final minutes = ref.watch(
      fourThoughtsPracticeProvider.select((practice) => practice.minutes),
    );
    // Watched here, so that the last bell rings on into the dedication.
    final bell = ref.watch(fourThoughtsBellProvider);

    return Scaffold(
      body: switch (_stage) {
        _Stage.time => FourThoughtsTime(
          minutes: minutes,
          onChanged: _practice.setMinutes,
          onBegin: () => _show(_Stage.reflection),
          onClose: _close,
        ),
        _Stage.reflection => FourThoughtsReflection(
          firstThought: _done,
          time: Duration(minutes: minutes),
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
