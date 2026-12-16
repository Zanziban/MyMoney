import 'package:flutter/material.dart';

class GlassAmbientBackground extends StatelessWidget {
  final Widget child;

  const GlassAmbientBackground({
    super.key,
    required this.child,
  });

  static final Decoration _topRightGlowDecoration = BoxDecoration(
    shape: BoxShape.circle,
    gradient: RadialGradient(
      center: const Alignment(0.15, -0.15),
      radius: 0.78,
      colors: [
        const Color(0xFF001199).withValues(alpha: 0.85),
        const Color(0xFF00095C).withValues(alpha: 0.52),
        const Color(0xFF00031F).withValues(alpha: 0.16),
        Colors.transparent,
      ],
      stops: const [0.0, 0.42, 0.72, 1.0],
    ),
  );

  static final Decoration _bottomLeftGlowDecoration = BoxDecoration(
    shape: BoxShape.circle,
    gradient: RadialGradient(
      center: const Alignment(-0.15, 0.15),
      radius: 0.78,
      colors: [
        const Color(0xFF00108C).withValues(alpha: 0.80),
        const Color(0xFF00084D).withValues(alpha: 0.46),
        const Color(0xFF00021A).withValues(alpha: 0.14),
        Colors.transparent,
      ],
      stops: const [0.0, 0.45, 0.74, 1.0],
    ),
  );

  static final Decoration _bottomRightGlowDecoration = BoxDecoration(
    shape: BoxShape.circle,
    gradient: RadialGradient(
      colors: [
        const Color(0xFF000C70).withValues(alpha: 0.42),
        Colors.transparent,
      ],
      stops: const [0.0, 1.0],
    ),
  );

  static final Decoration _vignetteDecoration = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.black.withValues(alpha: 0.45),
        Colors.black.withValues(alpha: 0.12),
        Colors.black.withValues(alpha: 0.35),
      ],
      stops: const [0.0, 0.5, 1.0],
    ),
  );

  static final Widget _ambientLayers = IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: -120,
          right: -110,
          width: 390,
          height: 390,
          child: DecoratedBox(decoration: _topRightGlowDecoration),
        ),
        Positioned(
          bottom: -110,
          left: -110,
          width: 380,
          height: 380,
          child: DecoratedBox(decoration: _bottomLeftGlowDecoration),
        ),
        Positioned(
          bottom: -70,
          right: -90,
          width: 240,
          height: 240,
          child: DecoratedBox(decoration: _bottomRightGlowDecoration),
        ),
        Positioned.fill(
          child: DecoratedBox(decoration: _vignetteDecoration),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF000000),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _ambientLayers,
          child,
        ],
      ),
    );
  }
}
