import 'package:flutter/material.dart';
import 'package:habloom/app/theme/habloom_colors.dart';

/// The streak flame from the design: a `flame` fill with a `flameDeep`
/// outline. The one filled accent icon of the app; decorative, so it is left
/// out of semantics.
class FlameIcon extends StatelessWidget {
  const new({this.size = 14, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _FlamePainter(fill: colors.flame, stroke: colors.flameDeep),
      ),
    );
  }
}

/// The design's flame path, drawn on a 24-unit grid.
class _FlamePainter extends CustomPainter {
  const new({required this.fill, required this.stroke});

  final Color fill;
  final Color stroke;

  static const double _grid = 24;
  static const double _strokeWidth = 1.6;

  // SVG: M12 3c1 3.5 5 5.5 5 10a5 5 0 0 1-10 0c0-2.5 1.5-4 2.5-5
  //      .3 1.7 1.2 2.6 2.2 3C12.5 9 12 6 12 3z
  static final Path _flame = Path()
    ..moveTo(12, 3)
    ..relativeCubicTo(1, 3.5, 5, 5.5, 5, 10)
    ..arcToPoint(const Offset(7, 13), radius: const Radius.circular(5))
    ..relativeCubicTo(0, -2.5, 1.5, -4, 2.5, -5)
    ..relativeCubicTo(0.3, 1.7, 1.2, 2.6, 2.2, 3)
    ..cubicTo(12.5, 9, 12, 6, 12, 3)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _grid, size.height / _grid)
      ..drawPath(_flame, Paint()..color = fill)
      ..drawPath(
        _flame,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_FlamePainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.stroke != stroke;
}
