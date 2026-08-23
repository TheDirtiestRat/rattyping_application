import 'package:flutter/material.dart';

class GradientFadeScrollView extends StatelessWidget {
  final Widget child;
  final double fadeDepth; // Percentage of height to fade (0.0 to 0.5)

  const GradientFadeScrollView({
    super.key,
    required this.child,
    this.fadeDepth = 0.15, // 15% fade at top and bottom
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Colors.transparent, // Top edge hidden
            Colors.black,       // Fully visible
            Colors.black,       // Fully visible
            Colors.transparent, // Bottom edge hidden
          ],
          stops: [
            0.0,
            fadeDepth,
            1.0 - fadeDepth,
            1.0,
          ],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn, // Uses the gradient's alpha channel to mask the child
      child: child,
    );
  }
}