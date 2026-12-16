import 'package:flutter/material.dart';

class GlassAmbientBackground extends StatelessWidget {
  final Widget child;

  const GlassAmbientBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF000000),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Semburat biru pekat di pojok kanan atas
          Positioned(
            top: -120,
            right: -110,
            width: 390,
            height: 390,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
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
                ),
              ),
            ),
          ),

          // Semburat biru pekat di pojok kiri bawah
          Positioned(
            bottom: -110,
            left: -110,
            width: 380,
            height: 380,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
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
                ),
              ),
            ),
          ),

          // Sentuhan biru halus di kanan bawah
          Positioned(
            bottom: -70,
            right: -90,
            width: 240,
            height: 240,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF000C70).withValues(alpha: 0.42),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Vignette gelap tipis supaya bagian tengah tetap pekat seperti referensi
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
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
                ),
              ),
            ),
          ),

          child,
        ],
      ),
    );
  }
}
