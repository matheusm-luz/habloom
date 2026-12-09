import 'package:flutter/rendering.dart';
import 'package:meta/meta.dart';

/// Where the Metrics line chart draws its points: x evenly spaced inside a
/// [horizontalPadding] on each side, y from 0% on the baseline to 100% on
/// the top guide line. `null` percents split the line into [segments].
@immutable
final class ChartGeometry {
  const new({
    required this.baselineY,
    required this.halfY,
    required this.fullY,
    required this.segments,
    required this.last,
  });

  factory of(List<int?> percents, Size size) {
    final bottom = size.height - bottomPadding;
    double yOf(int percent) => bottom - (bottom - topPadding) * percent / 100;

    final xs = pointXs(percents.length, size.width);

    final segments = <List<Offset>>[];
    var current = <Offset>[];
    Offset? last;
    for (var i = 0; i < percents.length; i++) {
      final percent = percents[i];
      if (percent == null) {
        if (current.isNotEmpty) segments.add(List.unmodifiable(current));
        current = [];
        continue;
      }
      last = Offset(xs[i], yOf(percent));
      current.add(last);
    }
    if (current.isNotEmpty) segments.add(List.unmodifiable(current));

    return ChartGeometry(
      baselineY: yOf(0),
      halfY: yOf(50),
      fullY: yOf(100),
      segments: List.unmodifiable(segments),
      last: last,
    );
  }

  /// The x of each of [count] points across [width]: evenly spaced from
  /// [horizontalPadding] to `width - horizontalPadding`, or centred when
  /// there is one.
  static List<double> pointXs(int count, double width) {
    if (count == 1) return [width / 2];
    final span = width - 2 * horizontalPadding;
    return [
      for (var i = 0; i < count; i++)
        horizontalPadding + span * i / (count - 1),
    ];
  }

  /// Space left and right of the first and last points.
  static const double horizontalPadding = 8;

  /// Space above the 100% line, so the emphasised last dot fits.
  static const double topPadding = 8;

  /// Space under the baseline.
  static const double bottomPadding = 6;

  final double baselineY;
  final double halfY;
  final double fullY;

  /// Runs of consecutive non-null points, oldest first.
  final List<List<Offset>> segments;

  /// The last non-null point, drawn emphasised; `null` with no data.
  final Offset? last;
}

/// The colors and guide labels of [MetricsChartPainter].
@immutable
final class MetricsChartStyle {
  const new({
    required this.guide,
    required this.baseline,
    required this.area,
    required this.line,
    required this.dotFill,
    required this.labelStyle,
    required this.fullLabel,
    required this.halfLabel,
  });

  final Color guide;
  final Color baseline;
  final Color area;
  final Color line;
  final Color dotFill;
  final TextStyle labelStyle;

  /// "100%".
  final String fullLabel;

  /// "50%".
  final String halfLabel;

  @override
  bool operator ==(Object other) =>
      other is MetricsChartStyle &&
      other.guide == guide &&
      other.baseline == baseline &&
      other.area == area &&
      other.line == line &&
      other.dotFill == dotFill &&
      other.labelStyle == labelStyle &&
      other.fullLabel == fullLabel &&
      other.halfLabel == halfLabel;

  @override
  int get hashCode => Object.hash(
    guide,
    baseline,
    area,
    line,
    dotFill,
    labelStyle,
    fullLabel,
    halfLabel,
  );
}

/// Draws the "Desempenho geral" chart: guide lines at 50% and 100%, the
/// baseline, per segment the area and the line, the guide labels over them,
/// then a dot per point with the last one emphasised. A lone point between gaps
/// is a dot only.
class MetricsChartPainter extends CustomPainter {
  const new({required this.percents, required this.style});

  final List<int?> percents;
  final MetricsChartStyle style;

  static const double _lineWidth = 3;
  static const double _dotRadius = 4;
  static const double _dotStroke = 2.5;
  static const double _lastDotRadius = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = ChartGeometry.of(percents, size);

    final guide = Paint()
      ..color = style.guide
      ..strokeWidth = 1;
    for (final y in [geometry.fullY, geometry.halfY]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }
    canvas.drawLine(
      Offset(0, geometry.baselineY),
      Offset(size.width, geometry.baselineY),
      Paint()
        ..color = style.baseline
        ..strokeWidth = 1,
    );
    final area = Paint()..color = style.area;
    final line = Paint()
      ..color = style.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = _lineWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final segment in geometry.segments) {
      if (segment.length < 2) continue;
      final path = Path()..addPolygon(segment, false);
      // One subpath: baseline under the first point, the points, baseline
      // under the last point. (`addPolygon` would start a subpath of its own
      // and close back to the first point instead of the baseline.)
      final fill = Path()..moveTo(segment.first.dx, geometry.baselineY);
      for (final point in segment) {
        fill.lineTo(point.dx, point.dy);
      }
      fill
        ..lineTo(segment.last.dx, geometry.baselineY)
        ..close();
      canvas
        ..drawPath(fill, area)
        ..drawPath(path, line);
    }
    // Over the area, so a full chart does not hide them.
    _paintLabel(canvas, size, style.fullLabel, geometry.fullY);
    _paintLabel(canvas, size, style.halfLabel, geometry.halfY);

    final dotFill = Paint()..color = style.dotFill;
    final dotStroke = Paint()
      ..color = style.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = _dotStroke;
    for (final segment in geometry.segments) {
      for (final point in segment) {
        if (point == geometry.last) continue;
        canvas
          ..drawCircle(point, _dotRadius, dotFill)
          ..drawCircle(point, _dotRadius, dotStroke);
      }
    }
    if (geometry.last case final last?) {
      canvas.drawCircle(last, _lastDotRadius, Paint()..color = style.line);
    }
  }

  /// [text] right-aligned just above the guide line at [y].
  void _paintLabel(Canvas canvas, Size size, String text, double y) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style.labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, Offset(size.width - painter.width, y - painter.height))
      ..dispose();
  }

  @override
  bool shouldRepaint(MetricsChartPainter oldDelegate) =>
      !_sameList(oldDelegate.percents, percents) || oldDelegate.style != style;

  static bool _sameList(List<int?> a, List<int?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
