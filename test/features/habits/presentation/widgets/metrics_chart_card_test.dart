import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_painter.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/features/metrics/domain/metrics_summary.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  setUpAll(initializeDateFormatting);

  // Thursday: the week runs Fri 9 … Thu 15 Oct.
  final today = LocalDate(2026, 10, 15);

  /// Points of [period] with the done-of-5 counts in [done] (`null` = no
  /// counted day).
  List<MetricsPoint> points(MetricsPeriod period, List<int?> done) => [
    for (final (i, bucket) in bucketsOf(period, today).indexed)
      MetricsPoint(
        bucket: bucket,
        tally: switch (i < done.length ? done[i] : null) {
          final d? => CompletionTally(done: d, counted: 5),
          null => CompletionTally.zero,
        },
      ),
  ];

  Future<void> pump(
    WidgetTester tester,
    List<MetricsPoint> points, {
    MetricsPeriod period = MetricsPeriod.week,
    double width = 380,
  }) => pumpLocalized(
    tester,
    SizedBox(
      width: width,
      child: MetricsChartCard(period: period, points: points),
    ),
  );

  MetricsChartPainter painter(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(MetricsLineChart),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as MetricsChartPainter;

  final week = [1, 3, null, 4, 5, 2, 3];

  testWidgets('shows the title, caption and week labels', (tester) async {
    await pump(tester, points(MetricsPeriod.week, week));
    expect(find.text('Desempenho geral'), findsOneWidget);
    expect(find.text('% de hábitos cumpridos'), findsOneWidget);
    for (final label in ['Sex', 'Sáb', 'Dom', 'Seg', 'Ter', 'Qua', 'Qui']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(
      find.text('Seus dados aparecem aqui depois do primeiro dia.'),
      findsNothing,
    );
  });

  testWidgets('one chart 150 dp tall with the point percents', (tester) async {
    await pump(tester, points(MetricsPeriod.week, week));
    expect(find.byType(MetricsLineChart), findsOneWidget);
    final paint = find.descendant(
      of: find.byType(MetricsLineChart),
      matching: find.byType(CustomPaint),
    );
    expect(tester.getSize(paint).height, MetricsLineChart.chartHeight);
    expect(MetricsLineChart.chartHeight, 150);
    expect(painter(tester).percents, [20, 60, null, 80, 100, 40, 60]);
  });

  testWidgets('reads as one summary', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, points(MetricsPeriod.week, week));
    expect(
      find.bySemanticsLabel(
        'Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, '
        'Seg 80%, Ter 100%, Qua 40%, Qui 60%',
      ),
      findsOneWidget,
    );
    // The labels under the chart are not read separately.
    expect(find.bySemanticsLabel('Sex'), findsNothing);
    handle.dispose();
  });

  testWidgets('no data: no line and the no-data message', (tester) async {
    await pump(tester, points(MetricsPeriod.week, const []));
    final geometry = ChartGeometry.of(
      painter(tester).percents,
      const Size(300, 150),
    );
    expect(geometry.segments, isEmpty);
    expect(
      find.text('Seus dados aparecem aqui depois do primeiro dia.'),
      findsOneWidget,
    );
  });

  testWidgets('12 month labels fit at 360 dp', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      points(MetricsPeriod.year, List.filled(12, 3)),
      period: MetricsPeriod.year,
      width: 360 - 2 * 16,
    );
    expect(tester.takeException(), isNull);
    for (final label in ['Nov', 'Dez', 'Jan', 'Out']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });
}
