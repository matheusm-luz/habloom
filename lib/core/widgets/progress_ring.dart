import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A circular progress ring: a full [trackColor] circle with a [color] arc
/// from the top, clockwise, for [value] (0 to 1). Changes of [value] animate,
/// unless the platform asks to disable animations. [center] sits in the
/// middle. Decorative: the caller provides the semantics.
class ProgressRing extends StatelessWidget {
  const new({
    required this.value,
    required this.size,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
    this.center,
    super.key,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;
  final Widget? center;

  static const Duration _duration = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0, 1)),
        duration: animate ? _duration : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (context, animated, child) => CustomPaint(
          painter: _RingPainter(
            value: animated,
            strokeWidth: strokeWidth,
            color: color,
            trackColor: trackColor,
          ),
          child: child,
        ),
        child: center == null ? null : Center(child: center),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({
    required this.value,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
  });

  final double value;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    canvas.drawCircle(
      middle,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    // A zero sweep with a round cap would still draw a dot.
    if (value <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: middle, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
