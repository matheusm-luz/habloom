import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:habloom/app/theme/habloom_colors.dart';

/// The day-complete burst around the progress ring: petals in the logo
/// colors fly out from the ring and fade, driven by `animation` (0 to 1).
/// Purely visual: it ignores pointers and has no semantics. The progress
/// card builds it only while the celebration plays.
class DayCompleteCelebration extends AnimatedWidget {
  const new({required Animation<double> animation, super.key})
    : super(listenable: animation);

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          painter: _BurstPainter(
            progress: _animation.value,
            petal: colors.logoPetal,
            center: colors.logoCenter,
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.petal,
    required this.center,
  });

  final double progress;
  final Color petal;
  final Color center;

  static const int _petals = 10;
  static const double _petalRadius = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(progress.clamp(0, 1));
    final opacity = 1 - Curves.easeIn.transform(progress.clamp(0, 1));
    if (opacity <= 0) return;

    final middle = size.center(Offset.zero);
    final startDistance = size.shortestSide * 0.3;
    final endDistance = size.shortestSide * 0.5;
    final distance = startDistance + (endDistance - startDistance) * t;
    final radius = _petalRadius * (1 - 0.4 * t);

    for (var i = 0; i < _petals; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / _petals;
      final at = middle + Offset(math.cos(angle), math.sin(angle)) * distance;
      final color = i.isEven ? petal : center;
      canvas.drawCircle(
        at,
        radius,
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.petal != petal ||
      oldDelegate.center != center;
}
