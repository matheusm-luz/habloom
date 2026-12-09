import 'dart:math' as math;

/// The Habloom flower's shape on a 24-unit grid: five round petals around a
/// round centre. Pure Dart, so the in-app painter and the Android brand asset
/// generators (`tool/brand/`) share the same numbers.
class FlowerGeometry {
  /// [gapWidth] is the width of the ring cut out around the centre in the
  /// single-colour silhouette (launcher monochrome layer, notification icon).
  const new({this.gapWidth = defaultGapWidth});

  static const double grid = 24;
  static const int petalCount = 5;
  static const double petalRadius = 3.6;
  static const double petalDistance = 5.5;
  static const double centerRadius = 3;
  static const double strokeWidth = 0.8;
  static const double defaultGapWidth = 1;

  /// Distance from the middle to the farthest petal edge.
  static const double outerRadius = petalDistance + petalRadius;

  final double gapWidth;

  math.Point<double> get middle => const math.Point(grid / 2, grid / 2);

  /// Petal centres, the first straight up, then clockwise 72° apart.
  List<math.Point<double>> get petalCentres => [
    for (var i = 0; i < petalCount; i++) petalCentre(i),
  ];

  /// Angle of petal [i] in radians (screen coordinates, y down).
  static double petalAngle(int i) =>
      -math.pi / 2 + i * 2 * math.pi / petalCount;

  math.Point<double> petalCentre(int i) {
    final angle = petalAngle(i);
    return math.Point(
      middle.x + math.cos(angle) * petalDistance,
      middle.y + math.sin(angle) * petalDistance,
    );
  }
}
