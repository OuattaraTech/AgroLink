import 'package:flutter/material.dart';

/// Bloc de placeholder animé (shimmer) sans dépendance externe.
///
/// Usage :
/// ```
/// Skeleton(width: 120, height: 16, radius: 8)
/// Skeleton.box(height: 80, radius: 14)
/// Skeleton.circle(size: 40)
/// ```
class Skeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const Skeleton({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
    this.margin,
  });

  factory Skeleton.box({Key? key, double? width, required double height, double radius = 14}) =>
      Skeleton(key: key, width: width, height: height, radius: radius);

  factory Skeleton.circle({Key? key, required double size}) =>
      Skeleton(key: key, width: size, height: size, radius: size / 2);

  factory Skeleton.line({Key? key, double? width, double height = 14, double radius = 6}) =>
      Skeleton(key: key, width: width, height: height, radius: radius);

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        // Shimmer slide-left-to-right
        final t = _ctrl.value;
        return Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          margin: widget.margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(0 + 2 * t, 0),
              colors: const [
                Color(0xFFE8E8E4),
                Color(0xFFF3F3EF),
                Color(0xFFE8E8E4),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}
