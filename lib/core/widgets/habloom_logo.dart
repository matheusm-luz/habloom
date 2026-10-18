import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The provisional Habloom logo: a small flower and the "Habloom" wordmark.
/// Screen readers announce it once, as the app name.
class HabloomLogo extends StatelessWidget {
  const new({super.key});

  static const double _flowerSize = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final name = AppLocalizations.of(context).appTitle;
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size.square(_flowerSize),
            painter: _FlowerPainter(
              petal: colors.logoPetal,
              center: colors.logoCenter,
              stroke: colors.flameDeep,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            name,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
        ],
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
