import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';

/// The middle of the painting, filling its parent.
class RefugePicture extends StatelessWidget {
  const RefugePicture({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ColoredBox(
      color: fourThoughtsBackground,
      // Large enough to leave the painting's own border out.
      child: Transform.scale(
        scale: 1.06,
        child: SizedBox.expand(
          child: FourThoughtsImage(
            asset: asset,
            fit: BoxFit.cover,
            // On the main figure.
            alignment: const Alignment(0, -0.06),
          ),
        ),
      ),
    ),
  );
}
