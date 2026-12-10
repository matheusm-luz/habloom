import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_painter.dart';

void main() {
  const size = Size(300, 150);

  group('ChartGeometry', () {
    final geometry = ChartGeometry.of(const [20, 60, null, 80], size);

    test('splits the points into segments at gaps', () {
      expect(geometry.segments.map((s) => s.length), [2, 1]);
    });

    test('spaces x evenly inside the padding', () {
      const step = (300 - 2 * ChartGeometry.horizontalPadding) / 3;
      expect(geometry.segments[0][0].dx, ChartGeometry.horizontalPadding);
      expect(geometry.segments[0][1].dx, closeTo(8 + step, 1e-9));
      expect(geometry.segments[1][0].dx, 300 - 8);
    });

    test('puts 0%, 50% and 100% on the baseline and guide lines', () {
      final ends = ChartGeometry.of(const [0, 50, 100], size);
      final ys = ends.segments.single.map((p) => p.dy).toList();
      expect(ys, [ends.baselineY, ends.halfY, ends.fullY]);
      expect(ends.baselineY, 150 - ChartGeometry.bottomPadding);
      expect(ends.fullY, ChartGeometry.topPadding);
    });

    test('last is the last non-null point', () {
      expect(geometry.last, geometry.segments[1][0]);
      expect(ChartGeometry.of(const [40, null], size).last?.dx, 8);
    });

    test('all null gives no segments and no last point', () {
      final empty = ChartGeometry.of(const [null, null, null], size);
      expect(empty.segments, isEmpty);
      expect(empty.last, isNull);
    });

    test('a single value is one one-point segment', () {
      final single = ChartGeometry.of(const [null, 70, null], size);
      expect(single.segments.single, hasLength(1));
    });
  });

  group('MetricsChartPainter.shouldRepaint', () {
    MetricsChartStyle style({Color line = Colors.green}) => MetricsChartStyle(
      guide: Colors.grey,
      baseline: Colors.brown,
      area: Colors.lightGreen,
      line: line,
      dotFill: Colors.white,
      labelStyle: const TextStyle(fontSize: 10),
      fullLabel: '100%',
      halfLabel: '50%',
    );

    MetricsChartPainter painter(List<int?> percents, {Color? line}) =>
        MetricsChartPainter(
          percents: percents,
          style: line == null ? style() : style(line: line),
        );

    test('repaints when the percents or colors change', () {
      expect(
        painter(const [1, 2]).shouldRepaint(painter(const [1, 3])),
        isTrue,
      );
      expect(
        painter(const [1, 2])
            .shouldRepaint(painter(const [1, 2], line: Colors.red)),
        isTrue,
      );
    });

    test('does not repaint for equal data and style', () {
      expect(
        painter(const [1, null]).shouldRepaint(painter([1, null])),
        isFalse,
      );
    });
  });

  group('MetricsChartPainter.paint', () {
    const style = MetricsChartStyle(
      guide: Colors.grey,
      baseline: Colors.brown,
      area: Colors.lightGreen,
      line: Colors.green,
      dotFill: Colors.white,
      labelStyle: TextStyle(fontSize: 10),
      fullLabel: '100%',
      halfLabel: '50%',
    );

    Future<void> pumpChart(WidgetTester tester, List<int?> percents) =>
        tester.pumpWidget(
          Center(
            child: CustomPaint(
              size: size,
              painter: MetricsChartPainter(percents: percents, style: style),
            ),
          ),
        );

    testWidgets('the area fills down to the baseline under every point', (
      tester,
    ) async {
      // Rising then flat: the bug closed the area back to the first point,
      // leaving the bottom-left corner empty.
      await pumpChart(tester, const [60, 100, 100]);
      final geometry = ChartGeometry.of(const [60, 100, 100], size);
      final first = geometry.segments.single.first;
      final last = geometry.segments.single.last;
      expect(
        find.byType(CustomPaint),
        paints..path(
          color: Colors.lightGreen,
          includes: [
            Offset(first.dx + 2, geometry.baselineY - 2),
            Offset(first.dx + 2, first.dy + 4),
            Offset(last.dx - 2, geometry.baselineY - 2),
          ],
          excludes: [Offset(first.dx + 2, geometry.fullY - 4)],
        ),
      );
    });

    testWidgets('the guide labels are painted over the area', (tester) async {
      await pumpChart(tester, const [100, 100]);
      expect(
        find.byType(CustomPaint),
        paints
          ..path(color: Colors.lightGreen)
          ..paragraph()
          ..paragraph(),
      );
    });
  });
}
