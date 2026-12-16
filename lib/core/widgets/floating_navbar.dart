import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class FloatingNavbar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onActionTap;
  final IconData actionIcon;

  const FloatingNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onActionTap,
    this.actionIcon = Icons.search_rounded,
  });

  @override
  State<FloatingNavbar> createState() => _FloatingNavbarState();
}

class _FloatingNavbarState extends State<FloatingNavbar>
    with SingleTickerProviderStateMixin {
  static const _items = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Beranda',
    ),
    _NavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      label: 'Transaksi',
    ),
    _NavItem(
      icon: Icons.donut_small_outlined,
      activeIcon: Icons.donut_small_rounded,
      label: 'Statistik',
    ),
    _NavItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: 'Anggaran',
    ),
  ];

  static const _animDuration = Duration(milliseconds: 300);
  static const _itemDuration = Duration(milliseconds: 220);

  static final BorderRadius _pillRadius = BorderRadius.circular(999);
  static final BoxDecoration _pillDecoration = BoxDecoration(
    borderRadius: _pillRadius,
    color: Colors.white.withValues(alpha: 0.10),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.25),
      width: 0.85,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.22),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ],
  );

  late final AnimationController _controller;
  late final CurvedAnimation _positionCurve;
  late double _startAlignX;
  late double _targetAlignX;

  double _alignmentXForIndex(int index) {
    final count = _items.length;
    if (count <= 1) return 0;
    final clamped = index.clamp(0, count - 1);
    return -1.0 + (2.0 * clamped / (count - 1));
  }

  @override
  void initState() {
    super.initState();
    _startAlignX = _alignmentXForIndex(widget.currentIndex);
    _targetAlignX = _startAlignX;
    _controller = AnimationController(
      vsync: this,
      duration: _animDuration,
      value: 1.0,
    );
    _positionCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant FloatingNavbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _startAlignX = _currentAnimatedAlignX();
      _targetAlignX = _alignmentXForIndex(widget.currentIndex);
      _controller.forward(from: 0.0);
    }
  }

  double _currentAnimatedAlignX() {
    return _startAlignX + (_targetAlignX - _startAlignX) * _positionCurve.value;
  }

  @override
  void dispose() {
    _positionCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        0,
        18,
        bottomInset > 0 ? bottomInset + 8 : 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: _GlassSurface(
              padding: const EdgeInsets.all(5),
              child: SizedBox(
                height: 54,
                child: Stack(
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final count = _items.length;
                        final itemWidth =
                            count > 0 ? constraints.maxWidth / count : 0.0;

                        return RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              final alignX = _startAlignX +
                                  (_targetAlignX - _startAlignX) *
                                      _positionCurve.value;

                              final t = _controller.value;
                              final swell = 4.0 * t * (1.0 - t);
                              final scaleX = 1.0 + (0.10 * swell);
                              final scaleY = 1.0 + (0.05 * swell);

                              return Align(
                                alignment: Alignment(alignX, 0),
                                child: SizedBox(
                                  width: itemWidth,
                                  height: double.infinity,
                                  child: Transform.scale(
                                    scaleX: scaleX,
                                    scaleY: scaleY,
                                    child: child,
                                  ),
                                ),
                              );
                            },
                            child: DecoratedBox(
                              decoration: _pillDecoration,
                            ),
                          ),
                        );
                      },
                    ),
                    Row(
                      children: List.generate(_items.length, (index) {
                        final item = _items[index];
                        final selected = index == widget.currentIndex;

                        return Expanded(
                          child: _NavbarTabButton(
                            item: item,
                            selected: selected,
                            duration: _itemDuration,
                            curve: Curves.easeOutCubic,
                            onTap: () => widget.onTap(index),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.onActionTap != null) ...[
            const SizedBox(width: 10),
            GestureDetector(
              onTap: widget.onActionTap,
              child: _GlassSurface(
                padding: const EdgeInsets.all(17),
                child: Icon(
                  widget.actionIcon,
                  size: 24,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavbarTabButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  const _NavbarTabButton({
    required this.item,
    required this.selected,
    required this.duration,
    required this.curve,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final targetIconColor =
        selected ? Colors.white : Colors.white.withValues(alpha: 0.45);
    final targetTextColor =
        selected ? Colors.white : Colors.white.withValues(alpha: 0.72);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1.0,
                duration: duration,
                curve: curve,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: targetIconColor),
                  duration: duration,
                  curve: curve,
                  builder: (context, color, _) {
                    return Icon(
                      selected ? (item.activeIcon ?? item.icon) : item.icon,
                      size: 21,
                      color: color ?? targetIconColor,
                    );
                  },
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: duration,
                curve: curve,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: targetTextColor,
                ),
                child: Text(item.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Permukaan kaca: blur + saturasi dinaikkan + tint tipis + rim light.
class _GlassSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _GlassSurface({required this.child, this.padding});

  static final BorderRadius _radius = BorderRadius.circular(999);

  static final BoxDecoration _outerShadowDecoration = BoxDecoration(
    borderRadius: _radius,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.30),
        blurRadius: 16,
        spreadRadius: -2,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static final BoxDecoration _innerTintDecoration = BoxDecoration(
    borderRadius: _radius,
    color: AppColors.surfaceContainer.withValues(alpha: 0.14),
  );

  static const _edgePainter = _GlassEdgePainter();

  static final ImageFilter _glassFilter = ImageFilter.compose(
    outer: ImageFilter.blur(
      sigmaX: 14,
      sigmaY: 10,
      tileMode: TileMode.clamp,
    ),
    inner: const ColorFilter.matrix(<double>[
      1.25,
      -0.20,
      -0.05,
      0,
      0,
      -0.08,
      1.12,
      -0.04,
      0,
      0,
      -0.08,
      -0.20,
      1.28,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _outerShadowDecoration,
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: _glassFilter,
          child: CustomPaint(
            foregroundPainter: _edgePainter,
            child: Container(
              padding: padding,
              decoration: _innerTintDecoration,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Rim light tipis di tepi permukaan kaca.
class _GlassEdgePainter extends CustomPainter {
  const _GlassEdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final radius = Radius.circular(size.height / 2);

    final outerRect = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final outer = RRect.fromRectAndRadius(outerRect, radius);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.68),
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.05),
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.45),
        ],
        stops: const [0.0, 0.3, 0.5, 0.72, 1.0],
      ).createShader(outerRect);

    canvas.drawRRect(outer, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassEdgePainter oldDelegate) => false;
}

class _NavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}
