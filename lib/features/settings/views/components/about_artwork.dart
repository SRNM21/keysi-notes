import 'package:flutter/material.dart';

class AboutArtwork extends StatelessWidget {
  final String assetPath;
  final String semanticLabel;
  final double maxWidth;
  final double aspectRatio;

  const AboutArtwork({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    required this.maxWidth,
    required this.aspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    final int cacheWidth = (maxWidth * MediaQuery.devicePixelRatioOf(context))
        .round();

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth > 0 ? cacheWidth : null,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}
