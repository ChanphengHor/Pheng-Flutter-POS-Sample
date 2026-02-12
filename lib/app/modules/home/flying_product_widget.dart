import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../model/product.dart';

class FlyingProductWidget extends StatefulWidget {
  final Product product;
  final Offset startPosition; // global
  final Size startSize;
  final Offset endPosition; // global (ideally FAB center)
  final VoidCallback onComplete;
  final Widget? child; // optional custom flying visual

  const FlyingProductWidget({
    super.key,
    required this.product,
    required this.startPosition,
    required this.startSize,
    required this.endPosition,
    required this.onComplete,
    this.child,
  });

  @override
  State<FlyingProductWidget> createState() => _FlyingProductWidgetState();
}

class _FlyingProductWidgetState extends State<FlyingProductWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _t; // 0.0 → 1.0

  @override
  void initState() {
    super.initState();

    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _t = CurvedAnimation(
      parent: _c,
      curve: Curves.easeInOutCubic,
    );

    _c.forward().whenComplete(widget.onComplete);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Quadratic bezier for nice “curve to cart”
  Offset _quadraticBezier(Offset p0, Offset p1, Offset p2, double t) {
    final oneMinusT = 1.0 - t;
    final x = oneMinusT * oneMinusT * p0.dx +
        2 * oneMinusT * t * p1.dx +
        t * t * p2.dx;
    final y = oneMinusT * oneMinusT * p0.dy +
        2 * oneMinusT * t * p1.dy +
        t * t * p2.dy;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    // Start in the center of the product card
    final p0 = widget.startPosition + widget.startSize.center(Offset.zero);

    // End at the FAB center (you should pass this from fabKey renderBox)
    final p2 = widget.endPosition;

    // Control point: above the middle => nice arc
    final mid = Offset((p0.dx + p2.dx) / 2, (p0.dy + p2.dy) / 2);
    final p1 = mid.translate(0, -140); // curve height (tweak this)

    // Flying visual size (start size -> smaller)
    final startW = (widget.startSize.width * 0.55).clamp(22.0, 64.0);

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: true,
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, _) {
            final t = _t.value;

            final pos = _quadraticBezier(p0, p1, p2, t);

            // Shrink during flight
            final scale = lerpDouble(1.0, 0.35, Curves.easeIn.transform(t))!;

            // Fade out near the end
            final opacity = (t < 0.75)
                ? 1.0
                : lerpDouble(1.0, 0.0, (t - 0.75) / 0.25)!;

            // A tiny “pop” at start feels snappy
            final pop = (t < 0.12)
                ? lerpDouble(0.92, 1.02, t / 0.12)!
                : 1.0;

            final size = startW;

            return Stack(
              fit: StackFit.expand, // ✅ bounded
              children: [
                Positioned(
                  left: pos.dx - size / 2,
                  top: pos.dy - size / 2,
                  width: size,        // ✅ give it a size
                  height: size,       // ✅ give it a size
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale * pop,
                      child: widget.child ??
                          _defaultFlyingBubble(widget.product, size: size),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _defaultFlyingBubble(Product product, {required double size}) {
    return Material(
      color: Colors.transparent,
      elevation: 6,
      shape: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle, // ✅ real circle
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: ClipOval( // ✅ actually clips the image
          child: CachedNetworkImage(
            imageUrl: product.imageUrl,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            httpHeaders: const {
              'User-Agent': 'Mozilla/5.0',
              'Accept': 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
            },
            placeholder: (context, url) => const Center(
              child: Icon(
                Icons.fastfood,
                size: 24, // smaller for bubble
                color: Colors.grey,
              ),
            ),
            errorWidget: (context, url, error) {
              debugPrint('Image error: $error');
              return const Center(
                child: Icon(
                  Icons.fastfood,
                  size: 24,
                  color: Colors.grey,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
