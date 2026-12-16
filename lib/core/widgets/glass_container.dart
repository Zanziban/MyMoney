import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color borderColor;
  final double blurSigma;
  final bool enableSpecularEdge;
  final bool useBlur;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.gradient,
    this.backgroundColor,
    this.borderColor = AppColors.borderLight,
    this.blurSigma = 14,
    this.enableSpecularEdge = true,
    this.useBlur = true,
  });

  static final ColorFilter _saturationBoost = const ColorFilter.matrix(<double>[
    1.25, -0.20, -0.05, 0, 0,
    -0.08, 1.12, -0.04, 0, 0,
    -0.08, -0.20, 1.28, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  static final ImageFilter _defaultGlassFilter = ImageFilter.compose(
    outer: ImageFilter.blur(
      sigmaX: 16,
      sigmaY: 12,
      tileMode: TileMode.clamp,
    ),
    inner: _saturationBoost,
  );

  static final Map<double, ImageFilter> _filterCache = {
    16.0: _defaultGlassFilter,
  };

  static final List<BoxShadow> _glassShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.26),
      blurRadius: 14,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
  ];

  ImageFilter _resolveFilter() {
    final sigma = blurSigma.clamp(2.0, 28.0);
    return _filterCache.putIfAbsent(
      sigma,
      () => ImageFilter.compose(
        outer: ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma * 0.75,
          tileMode: TileMode.clamp,
        ),
        inner: _saturationBoost,
      ),
    );
  }

  Gradient _resolveGradient() {
    if (gradient != null) return gradient!;
    final baseColor = backgroundColor ?? AppColors.surfaceContainer;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: 0.13),
        Colors.white.withValues(alpha: 0.03),
        baseColor.withValues(alpha: useBlur ? 0.28 : 0.72),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: _resolveGradient(),
      border: enableSpecularEdge
          ? null
          : Border.all(color: borderColor, width: 1),
    );

    Widget content = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (enableSpecularEdge) {
      content = CustomPaint(
        foregroundPainter: _GlassCardEdgePainter(borderRadius: borderRadius),
        child: content,
      );
    }

    if (!useBlur) {
      return ClipRRect(
        borderRadius: radius,
        child: content,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: _glassShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: _resolveFilter(),
          child: content,
        ),
      ),
    );
  }
}

class _GlassCardEdgePainter extends CustomPainter {
  final double borderRadius;

  const _GlassCardEdgePainter({required this.borderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final radius = Radius.circular(borderRadius);

    final outerRect =
        Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final outer = RRect.fromRectAndRadius(outerRect, radius);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.60),
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.04),
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.38),
        ],
        stops: const [0.0, 0.3, 0.5, 0.72, 1.0],
      ).createShader(outerRect);

    canvas.drawRRect(outer, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassCardEdgePainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius;
}
