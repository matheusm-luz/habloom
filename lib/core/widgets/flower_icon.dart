import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:habloom/app/theme/habloom_colors.dart';

/// The Habloom flower: five `logoPetal` petals around a `logoCenter` center,
/// outlined in `flameDeep`. Used by the logo and as the Agenda's flower
/// accent; decorative, so it is left out of semantics.
class FlowerIcon extends StatelessWidget {
  const new({this.size = 22, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _FlowerPainter(
          petal: colors.logoPetal,
          center: colors.logoCenter,
          stroke: colors.flameDeep,
        ),
      ),
    );
  }
}

/// Five round petals around a center, drawn on a 24-unit grid.
class _FlowerPainter extends CustomPainter {
  const new({required this.petal, required this.center, required this.stroke});

  final Color petal;
  final Color center;
  final Color stroke;

  static const double _grid = 24;
  static const double _petalRadius = 3.6;
  static const double _petalDistance = 5.5;
  static const double _centerRadius = 3;
  static const double _strokeWidth = 0.8;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _grid, size.height / _grid);
    const middle = Offset(_grid / 2, _grid / 2);
    final fill = Paint()..color = petal;
    final outline = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5;
      final at =
          middle + Offset(math.cos(angle), math.sin(angle)) * _petalDistance;
      canvas
        ..drawCircle(at, _petalRadius, fill)
        ..drawCircle(at, _petalRadius, outline);
    }
    canvas
      ..drawCircle(middle, _centerRadius, Paint()..color = center)
      ..drawCircle(middle, _centerRadius, outline);
  }

  @override
  bool shouldRepaint(_FlowerPainter oldDelegate) =>
      oldDelegate.petal != petal ||
      oldDelegate.center != center ||
      oldDelegate.stroke != stroke;
}
