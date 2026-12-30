import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/features/practice_path/presentation/widgets/practice_path_style.dart';

/// A card of frosted glass: what passes behind it shows through, blurred.
class PracticePathGlass extends StatelessWidget {
  const PracticePathGlass({
    super.key,
    this.isFaint = false,
    required this.child,
  });

  /// For a practice that is still closed.
  final bool isFaint;
  final Widget child;

  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) {
    final tone = pathGlass(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          if (!isFaint)
            BoxShadow(
              color: tone.shadow,
              blurRadius: 18,
              // Around the glass, not under it.
              blurStyle: BlurStyle.outer,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: _radius,
              color: isFaint ? tone.faint : tone.face,
              border: Border.all(color: isFaint ? tone.faintEdge : tone.edge),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Behind the whole path: the app's painting, as soft colours only.
class PracticePathBackground extends StatelessWidget {
  const PracticePathBackground({
    super.key,
    this.imageAsset = Brand.fourThoughtsImage,
  });

  /// Empty: the page's own colour.
  final String imageAsset;

  /// Read this small, a painting is a few soft spots of colour, so there is
  /// nothing to blur while the page scrolls.
  static const _pixels = 7;

  @override
  Widget build(BuildContext context) {
    if (imageAsset.isEmpty) return const SizedBox.expand();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(color: pathWash(context)),
          // Without the streaks at the painting's own edges.
          child: ClipRect(
            child: Transform.scale(
              scale: 1.4,
              child: Image(
                image: ResizeImage(AssetImage(imageAsset), width: _pixels),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, __, ___) => const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
