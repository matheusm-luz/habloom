import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_habit_list_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_period_selector.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_summary_tiles.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/features/metrics/domain/metrics_summary.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/metrics.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/pump_widget.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());

  // Thursday 2026-10-15 is the default test date.
  final today = LocalDate(2026, 10, 15);
  LocalDate oct(int day) => LocalDate(2026, 10, day);

  /// Two daily habits with some check-ins this week; opens Metrics at
  /// [width] dp.
  Future<void> seedAndOpen(WidgetTester tester, {double width = 412}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final ler = await seedHabit(
        db,
        name: 'Ler 10 páginas',
        icon: HabitIcon.reading,
        startDate: LocalDate(2026, 9, 1),
      );
      await seedCheckIns(db, ler, [
        for (var d = 9; d <= 15; d++)
          if (d != 11) oct(d),
      ]);
      final correr = await seedHabit(db, name: 'Correr');
      await seedCheckIns(db, correr, [oct(13)]);
    });
    await pumpHabloomApp(tester, database: db);
    await openMetrics(tester);
  }

  Finder segment(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(MetricsPeriodSegment),
  );

  group('AC13: on the screen', () {
    testWidgets('the selector is a tab bar of 48 dp tabs', (tester) async {
      final handle = tester.ensureSemantics();
      await seedAndOpen(tester);

      final bar = tester.getSemantics(find.byType(MetricsPeriodSelector));
      expect(bar.getSemanticsData().role, SemanticsRole.tabBar);
      expect(bar.label, 'Período');
      for (final (label, selected) in [
        ('Semana', true),
        ('Mês', false),
        ('Ano', false),
      ]) {
        final data = tester.getSemantics(segment(label)).getSemanticsData();
        expect(data.role, SemanticsRole.tab, reason: label);
        expect(
          data.flagsCollection.isSelected.toBoolOrNull(),
          selected,
          reason: label,
        );
        expect(tester.getSize(segment(label)).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });

    testWidgets('rows are 48 dp buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await seedAndOpen(tester);
      final row = findHabitRow('Ler 10 páginas');
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(row),
        matchesSemantics(
          label:
              'Ler 10 páginas: 86% de conclusão, sequência de 6 dias. '
              'Abrir detalhes.',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await seedAndOpen(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('Ano has no overflow at 360 dp', (tester) async {
      await seedAndOpen(tester, width: 360);
      await tester.tap(
        find.descendant(
          of: find.byType(MetricsPeriodSelector),
          matching: find.text('Ano'),
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Nov'), findsOneWidget);
    });
  });

  group('AC13: labels', () {
    setUpAll(initializeDateFormatting);

    testWidgets('tiles, chart and rows read as in the spec', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(412, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final instant = DateTime.utc(2026, 10);
      final ler = Habit(
        id: 'ler',
        name: 'Ler 10 páginas',
        icon: HabitIcon.reading,
        schedule: const DailySchedule(),
        startDate: LocalDate(2026, 1, 1),
        sortOrder: 0,
        createdAt: instant,
        updatedAt: instant,
      );
      // Fri 20%, Sat 60%, Sun no data, then 80, 100, 40 and 60%.
      final done = [1, 3, null, 4, 5, 2, 3];
      final points = [
        for (final (i, bucket) in bucketsOf(MetricsPeriod.week, today).indexed)
          MetricsPoint(
            bucket: bucket,
            tally: switch (done[i]) {
              final d? => CompletionTally(done: d, counted: 5),
              null => CompletionTally.zero,
            },
          ),
      ];

      await pumpLocalized(
        tester,
        SizedBox(
          width: 380,
          child: Column(
            children: [
              const MetricsSummaryTiles(
                percent: 92,
                trend: 6,
                checkIns: 22,
                period: MetricsPeriod.week,
              ),
              MetricsChartCard(period: MetricsPeriod.week, points: points),
              MetricsHabitListCard(
                rows: [MetricsHabitRow(habit: ler, percent: 92, streak: 35)],
                onOpen: (_) {},
              ),
            ],
          ),
        ),
      );

      const chart =
          'Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, '
          'Seg 80%, Ter 100%, Qua 40%, Qui 60%';
      const row =
          'Ler 10 páginas: 92% de conclusão, sequência de 35 dias. '
          'Abrir detalhes.';
      for (final label in [
        'Média geral: 92%',
        'Variação: mais 6 pontos em relação à semana passada',
        '22 check-ins',
        chart,
        row,
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      handle.dispose();
    });
  });
}
