import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';

/// The main figure of the painting, close up, filling its parent.
///
/// PLACEHOLDER: a practitioner has to confirm that he is the one the text
/// describes.
class GuruYogaPicture extends StatelessWidget {
  const GuruYogaPicture({
    super.key,
    this.asset = Brand.fourThoughtsImage,
    this.zoom = 2.9,
  });

  final String asset;

  /// How much larger than when the painting is as wide as this.
  final double zoom;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ColoredBox(
      color: fourThoughtsBackground,
      child: Transform.scale(
        scale: zoom,
        child: SizedBox.expand(
          child: FourThoughtsImage(
            asset: asset,
            fit: BoxFit.cover,
            sharpness: 2,
            // On him.
            alignment: const Alignment(0, 0.07),
          ),
        ),
      ),
    ),
  );
}
