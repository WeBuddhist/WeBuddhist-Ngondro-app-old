import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_count.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_numbers.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';

/// The image and the prayer, and below them a large place to tap after each
/// round. The screen stays on: a round takes a while.
class RefugeCounting extends StatefulWidget {
  const RefugeCounting({
    super.key,
    required this.count,
    required this.imageAsset,
    required this.imageOpen,
    required this.onImageOpen,
    required this.onRound,
    required this.onUndo,
    required this.onAddByHand,
    required this.onFinish,
    required this.onLeave,
  });

  final RefugeCount count;
  final String imageAsset;

  /// The image is shown whole; a tap anywhere on it counts too.
  final bool imageOpen;
  final ValueChanged<bool> onImageOpen;
  final VoidCallback onRound;
  final VoidCallback onUndo;
  final VoidCallback onAddByHand;
  final VoidCallback onFinish;
  final VoidCallback onLeave;

  @override
  State<RefugeCounting> createState() => _RefugeCountingState();
}

class _RefugeCountingState extends State<RefugeCounting> {
  bool _showEnglish = false;

  @override
  void initState() {
    super.initState();
    ReelWakelock.hold(this);
  }

  @override
  void dispose() {
    ReelWakelock.release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.imageOpen ? _buildWholeImage(context) : _buildPage(context);

  Widget _buildPage(BuildContext context) {
    final l10n = context.l10n;
    final height = MediaQuery.sizeOf(context).height;
    return FourThoughtsPage(
      color: fourThoughtsBackground,
      fills: true,
      leading: FourThoughtsRoundButton(
        icon: AppAssets.x,
        label: l10n.four_thoughts_leave,
        onPressed: widget.onLeave,
      ),
      middle: Semantics(
        header: true,
        child: Text(
          l10n.refuge_short_title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.surfaceWhite,
          ),
        ),
      ),
      trailing: TextButton(
        onPressed: widget.count.additions.isEmpty ? null : widget.onUndo,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.surfaceWhite,
          disabledForegroundColor: AppColors.surfaceWhite.withValues(
            alpha: 0.4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(l10n.undo, style: const TextStyle(fontSize: 15)),
      ),
      footer: Row(
        spacing: 10,
        children: [
          Expanded(
            child: FourThoughtsButton.outlined(
              label: l10n.refuge_add_by_hand,
              compact: true,
              onPressed: widget.onAddByHand,
            ),
          ),
          Expanded(
            child: FourThoughtsButton(
              label: l10n.refuge_finish,
              compact: true,
              onPressed: widget.onFinish,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          _MalaCircle(
            size: (height * 0.24).clamp(120, 204),
            progress: widget.count.malaProgress,
            imageAsset: widget.imageAsset,
            onTap: () => widget.onImageOpen(true),
          ),
          const SizedBox(height: 12),
          // As high as the longer of the two, so that nothing moves from one
          // language to the other.
          IndexedStack(
            alignment: Alignment.center,
            index: _showEnglish ? 1 : 0,
            children: [
              Text(
                withTibetanLineBreakOpportunities(refugePrayer.join('\n')),
                locale: const Locale('bo'),
                textAlign: TextAlign.center,
                style: fourThoughtsTibetanStyle.copyWith(
                  fontSize: 18,
                  height: 1.6,
                ),
              ),
              Text(
                refugePrayerMeaning,
                locale: const Locale('en'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFontConfig.getFontFamily(
                    'en',
                    FontType.content,
                  ),
                  fontSize: 15,
                  height: 1.45,
                  color: fourThoughtsSecondaryText,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => setState(() => _showEnglish = !_showEnglish),
            style: TextButton.styleFrom(
              foregroundColor: fourThoughtsSecondaryText,
              minimumSize: const Size(48, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              _showEnglish
                  ? l10n.four_thoughts_show_tibetan
                  : l10n.four_thoughts_show_english,
              style: const TextStyle(
                fontSize: 14,
                decoration: TextDecoration.underline,
                decorationColor: fourThoughtsSecondaryText,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: _RoundButton(widget.count, onTap: widget.onRound)),
        ],
      ),
    );
  }

  Widget _buildWholeImage(BuildContext context) {
    final l10n = context.l10n;
    final today = refugeNumber(context, widget.count.today);
    return FourThoughtsPage(
      color: fourThoughtsBackground,
      scrolls: false,
      leading: FourThoughtsRoundButton(
        icon: AppAssets.x,
        label: l10n.close,
        onPressed: () => widget.onImageOpen(false),
      ),
      trailing: const SizedBox.shrink(),
      child: Semantics(
        button: true,
        label: l10n.refuge_count_one(today),
        excludeSemantics: true,
        onTap: widget.onRound,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onRound,
          child: Column(
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: FourThoughtsImage(
                    asset: widget.imageAsset,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        refugePrayer.last,
                        locale: const Locale('bo'),
                        style: fourThoughtsTibetanStyle.copyWith(
                          fontSize: 18,
                          height: 1.6,
                          color: fourThoughtsSecondaryText,
                        ),
                      ),
                      Text(
                        today,
                        style: fourThoughtsTitleStyle(context, size: 60),
                      ),
                      _Hint(_malasOr(context, l10n.refuge_tap_anywhere)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _malasOr(BuildContext context, String hint) =>
      _malasDone(context, widget.count) ?? hint;
}

/// Said right after every 108th round of the day.
String? _malasDone(BuildContext context, RefugeCount count) =>
    count.isMalaFull ? context.l10n.refuge_malas_done(count.malas) : null;

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: fourThoughtsGold,
    ),
  );
}

/// The image in a ring that fills once every 108 rounds. A tap opens it whole.
class _MalaCircle extends StatelessWidget {
  const _MalaCircle({
    required this.size,
    required this.progress,
    required this.imageAsset,
    required this.onTap,
  });

  final double size;
  final double progress;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final circle = CustomPaint(
      painter: FourThoughtsRingPainter(AlwaysStoppedAnimation(progress)),
      child: SizedBox.square(
        dimension: size,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ClipOval(
            child: FourThoughtsImage(
              asset: imageAsset,
              fit: BoxFit.cover,
              // On the main figure.
              alignment: const Alignment(0, -0.2),
            ),
          ),
        ),
      ),
    );
    if (imageAsset.isEmpty) return circle;
    return Tooltip(
      message: context.l10n.four_thoughts_show_image,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: circle,
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton(this.count, {required this.onTap});

  final RefugeCount count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = refugeNumber(context, count.today);
    return Semantics(
      button: true,
      label: l10n.refuge_count_one(today),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fourThoughtsMaroon,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: fourThoughtsTrack),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: double.infinity,
              minHeight: 180,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      today,
                      style: fourThoughtsTitleStyle(context, size: 80),
                    ),
                  ),
                  Text(
                    l10n.refuge_count_line(
                      refugeNumber(context, count.total),
                      refugeNumber(context, count.goal),
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: fourThoughtsSecondaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Hint(
                    _malasDone(context, count) ?? l10n.refuge_tap_after_round,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
