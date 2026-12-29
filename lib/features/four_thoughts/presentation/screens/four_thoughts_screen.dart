import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/config/router/app_routes.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_practice_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_ending.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_reflection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The four thoughts as a guided practice: a recording for each thought,
/// then the dedication with the day counted. Opened again on the same day, it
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
  late bool _ended = _done >= fourThoughts.length;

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
    // Left between the last thought and the end. After this frame: a provider
    // can't change while the screen is being built.
    if (_ended) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _practice.finish();
      });
    }
  }

  void _end() {
    _practice.finish();
    setState(() => _ended = true);
  }

  /// Opened by a link, there is no page below to go back to.
  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    // Watched here, so that the last bell rings on into the dedication.
    final bell = ref.watch(fourThoughtsBellProvider);

    return Scaffold(
      body:
          _ended
              ? FourThoughtsEnding(onDone: _close)
              : FourThoughtsReflection(
                firstThought: _done,
                recording: ref.watch(fourThoughtsRecordingProvider),
                audio: ref.watch(fourThoughtsAudioProvider),
                imageAsset: widget.imageAsset,
                bell: bell,
                onThoughtDone: _practice.setDone,
                onFinished: _end,
                onLeave: _close,
              ),
    );
  }
}
