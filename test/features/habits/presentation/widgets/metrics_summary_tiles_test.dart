import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_summary_tiles.dart';
import 'package:habloom/features/habits/presentation/widgets/stat_tiles.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    int? percent = 92,
    int? trend = 6,
    int checkIns = 22,
    MetricsPeriod period = MetricsPeriod.week,
  }) => pumpLocalized(
    tester,
    SizedBox(
      width: 380,
      child: MetricsSummaryTiles(
        percent: percent,
        trend: trend,
        checkIns: checkIns,
        period: period,
      ),
    ),
  );

  StatTile tileWith(WidgetTester tester, String value) => tester.widget(
    find.ancestor(of: find.text(value), matching: find.byType(StatTile)),
  );

  testWidgets('shows the average, trend and check-ins', (tester) async {
    await pump(tester);
    expect(tileWith(tester, '92%').emphasized, isTrue);
    expect(find.text('média geral'), findsOneWidget);
    expect(tileWith(tester, '+6').emphasized, isFalse);
    expect(find.text('pts vs. semana passada'), findsOneWidget);
    expect(find.text('22'), findsOneWidget);
    expect(find.text('check-ins'), findsOneWidget);
  });

  testWidgets('a drop uses a minus sign; no change is 0', (tester) async {
    await pump(tester, trend: -3);
    expect(find.text('−3'), findsOneWidget);
    await pump(tester, trend: 0);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('the trend label follows the period', (tester) async {
    await pump(tester, period: MetricsPeriod.month);
    expect(find.text('pts vs. mês anterior'), findsOneWidget);
    await pump(tester, period: MetricsPeriod.year);
    expect(find.text('pts vs. ano anterior'), findsOneWidget);
  });

  testWidgets('one check-in is singular', (tester) async {
    await pump(tester, checkIns: 1);
    expect(find.text('check-in'), findsOneWidget);
  });

  testWidgets('empty shows dashes and 0', (tester) async {
    await pump(tester, percent: null, trend: null, checkIns: 0);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('0'), findsOneWidget);
  });

  group('semantics', () {
    Future<void> expectLabels(
      WidgetTester tester,
      List<String> labels, {
      int? percent = 92,
      int? trend = 6,
      int checkIns = 22,
    }) async {
      final handle = tester.ensureSemantics();
      await pump(tester, percent: percent, trend: trend, checkIns: checkIns);
      for (final label in labels) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      handle.dispose();
    }

    testWidgets('full', (tester) async {
      await expectLabels(tester, [
        'Média geral: 92%',
        'Variação: mais 6 pontos em relação à semana passada',
        '22 check-ins',
      ]);
    });

    testWidgets('one point down and no change', (tester) async {
      await expectLabels(tester, [
        'Variação: menos 1 ponto em relação à semana passada',
      ], trend: -1);
      await expectLabels(tester, [
        'Variação: sem variação em relação à semana passada',
      ], trend: 0);
    });

    testWidgets('empty', (tester) async {
      await expectLabels(
        tester,
        ['Média geral: —', 'Variação: sem dados', '0 check-ins'],
        percent: null,
        trend: null,
        checkIns: 0,
      );
    });
  });
}
