import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/learn/presentation/utils/reel_wakelock.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_counting_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_two_texts.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_prayer.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_picture.dart';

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

  final PracticeCount count;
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
    return PracticeCountingPage(
      title: l10n.refuge_short_title,
      count: widget.count,
      hint: l10n.refuge_tap_after_round,
      countLabel: _countLabel(context),
      onCount: widget.onRound,
      onUndo: widget.onUndo,
      onAddByHand: widget.onAddByHand,
      onFinish: widget.onFinish,
      onLeave: widget.onLeave,
      cards: [
        PracticeCard(
          child: Column(
            children: [
              if (widget.imageAsset.isNotEmpty)
                _ImageStrip(
                  height: (height * 0.17).clamp(90, 150),
                  imageAsset: widget.imageAsset,
                  onTap: () => widget.onImageOpen(true),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: PracticeTwoTexts(
                  showsSecond: _showEnglish,
                  tibetan: refugePrayer.join('\n'),
                  tibetanSize: 18,
                  other: refugePrayerMeaning,
                  otherSize: 15,
                ),
              ),
              PracticeTextLink(
                label:
                    _showEnglish
                        ? l10n.four_thoughts_show_tibetan
                        : l10n.four_thoughts_show_english,
                onTap: () => setState(() => _showEnglish = !_showEnglish),
              ),
            ],
          ),
        ),
        PracticeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: PracticeMala(
            widget.count,
            size: 60,
            picture: (_) => RefugePicture(asset: widget.imageAsset),
          ),
        ),
      ],
    );
  }

  Widget _buildWholeImage(BuildContext context) => PracticeTapAnywherePage(
    title: context.l10n.refuge_short_title,
    color: fourThoughtsBackground,
    count: widget.count,
    countLabel: _countLabel(context),
    onCount: widget.onRound,
    onClose: () => widget.onImageOpen(false),
    caption: Text(
      refugePrayer.last,
      locale: const Locale('bo'),
      style: fourThoughtsTibetanStyle.copyWith(
        fontSize: 18,
        height: 1.6,
        color: fourThoughtsSecondaryText,
      ),
    ),
    child: FourThoughtsImage(asset: widget.imageAsset, fit: BoxFit.contain),
  );

  String _countLabel(BuildContext context) => context.l10n.refuge_count_one(
    practiceNumber(context, widget.count.today),
  );
}

/// A strip of the image. A tap opens it whole.
class _ImageStrip extends StatelessWidget {
  const _ImageStrip({
    required this.height,
    required this.imageAsset,
    required this.onTap,
  });

  final double height;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.four_thoughts_show_image,
    child: Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: RefugePicture(asset: imageAsset),
        ),
      ),
    ),
  );
}
