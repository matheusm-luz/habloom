import 'package:flutter/material.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/flower_geometry.dart';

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

/// Five round petals around a center, drawn from [FlowerGeometry].
class _FlowerPainter extends CustomPainter {
  const new({required this.petal, required this.center, required this.stroke});

  final Color petal;
  final Color center;
  final Color stroke;

  static const _geometry = FlowerGeometry();

  @override
  void paint(Canvas canvas, Size size) {
    const grid = FlowerGeometry.grid;
    canvas.scale(size.width / grid, size.height / grid);
    final middle = Offset(_geometry.middle.x, _geometry.middle.y);
    final fill = Paint()..color = petal;
    final outline = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = FlowerGeometry.strokeWidth;

    for (final at in _geometry.petalCentres) {
      final centre = Offset(at.x, at.y);
      canvas
        ..drawCircle(centre, FlowerGeometry.petalRadius, fill)
        ..drawCircle(centre, FlowerGeometry.petalRadius, outline);
    }
    canvas
      ..drawCircle(middle, FlowerGeometry.centerRadius, Paint()..color = center)
      ..drawCircle(middle, FlowerGeometry.centerRadius, outline);
  }

  @override
  bool shouldRepaint(_FlowerPainter oldDelegate) =>
      oldDelegate.petal != petal ||
      oldDelegate.center != center ||
      oldDelegate.stroke != stroke;
}
