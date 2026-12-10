import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/flower_geometry.dart';

void main() {
  const geometry = FlowerGeometry();

  test('uses a 24-unit grid centred at (12, 12)', () {
    expect(FlowerGeometry.grid, 24);
    expect(geometry.middle, const math.Point<double>(12, 12));
  });

  test('has 5 petals of radius 3.6 at distance 5.5', () {
    expect(FlowerGeometry.petalCount, 5);
    expect(FlowerGeometry.petalRadius, 3.6);
    expect(FlowerGeometry.petalDistance, 5.5);
    expect(geometry.petalCentres, hasLength(5));
    for (final at in geometry.petalCentres) {
      expect(at.distanceTo(geometry.middle), closeTo(5.5, 1e-9));
    }
  });

  test('the first petal is straight up and the rest are 72° apart', () {
    final centres = geometry.petalCentres;
    expect(centres.first.x, closeTo(12, 1e-9));
    expect(centres.first.y, closeTo(12 - 5.5, 1e-9));
    for (var i = 0; i < 5; i++) {
      final angle = math.atan2(centres[i].y - 12, centres[i].x - 12);
      final expected = -math.pi / 2 + i * 2 * math.pi / 5;
      final delta = math.atan2(
        math.sin(angle - expected),
        math.cos(angle - expected),
      );
      expect(delta, closeTo(0, 1e-9));
    }
  });

  test('centre radius, outline and outer radius', () {
    expect(FlowerGeometry.centerRadius, 3);
    expect(FlowerGeometry.strokeWidth, 0.8);
    expect(FlowerGeometry.outerRadius, 5.5 + 3.6);
  });

  test('the silhouette cut-out width is a named parameter with a default', () {
    expect(geometry.gapWidth, FlowerGeometry.defaultGapWidth);
    expect(FlowerGeometry.defaultGapWidth, greaterThan(0));
    expect(const FlowerGeometry(gapWidth: 1.5).gapWidth, 1.5);
  });
}
