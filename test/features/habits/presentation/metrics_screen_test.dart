import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/metrics_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/day_details_card.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_habit_list_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_insight_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_period_selector.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_summary_tiles.dart';
import 'package:habloom/features/habits/presentation/widgets/recent_weeks_grid_card.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../helpers/agenda.dart';
import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_detail.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/metrics.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/scrolling.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  // Thursday 2026-10-15 is the default test date.
  final today = LocalDate(2026, 10, 15);
  LocalDate oct(int day) => LocalDate(2026, 10, day);
  LocalDate sep(int day) => LocalDate(2026, 9, day);

  setUp(() => db = createTestDatabase());

  /// Pumps the app on a 412 dp wide view tall enough to build the whole
  /// Metrics tab, and opens it.
  Future<ProviderContainer> pumpMetrics(
    WidgetTester tester, {
    Locale deviceLocale = const Locale('pt', 'BR'),
    Clock? clock,
  }) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpHabloomApp(
      tester,
      deviceLocale: deviceLocale,
      clock: clock,
      database: db,
    );
    await openMetrics(
      tester,
      label: deviceLocale.languageCode == 'en' ? 'Metrics' : 'Métricas',
    );
    return container;
  }

  Future<Habit> seed(
    WidgetTester tester,
    String name, {
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    bool archived = false,
    Clock? clock,
    Iterable<LocalDate> checkIns = const [],
  }) async => (await tester.runAsync(() async {
    final habit = await seedHabit(
      db,
      name: name,
      icon: HabitIcon.reading,
      schedule: schedule,
      startDate: startDate,
      archived: archived,
      clock: clock,
    );
    await seedCheckIns(db, habit, checkIns);
    return habit;
  }))!;

  /// The standard data set (today 15 Oct):
  /// - "Ler", daily from 1 Sep, done 9–15 Oct except the 11th;
  /// - "Correr", daily from 1 Oct, done on 13 Oct.
  ///
  /// Semana (9–15 Oct): Ler 6/7 = 86%, Correr 1/6 = 17%, overall 7/13 = 54%;
  /// the week before is 0/14, so the trend is +54.
  /// Mês (7 Sep – 18 Oct): Ler 6/39 = 15%, Correr 1/14 = 7%, overall 7/53 =
  /// 13%; the 6 weeks before have Ler's 1–6 Sep, 0/6, so +13.
  /// Ano (Nov 2025 – Oct 2026): Ler 6/45 = 13%, overall 7/59 = 12%; the year
  /// before has no data, so "—".
  Future<void> seedStandard(WidgetTester tester) async {
    await seed(
      tester,
      'Ler',
      startDate: sep(1),
      checkIns: [
        for (final d in [9, 10, 12, 13, 14, 15]) oct(d),
      ],
    );
    await seed(tester, 'Correr', checkIns: [oct(13)]);
  }

  Future<void> selectPeriod(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(MetricsPeriodSelector),
        matching: find.text(label),
      ),
    );
    await settle(tester);
  }

  MetricsPeriodSegment segment(WidgetTester tester, String label) =>
      tester.widget(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(MetricsPeriodSegment),
        ),
      );

  /// The tile values, left to right.
  List<String> tileValues(WidgetTester tester) {
    final tiles = find.byType(MetricsSummaryTiles);
    return [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: tiles, matching: find.byType(Text)),
      ))
        text.data!,
    ];
  }

  /// The labels under the chart, left to right.
  List<String> chartLabels(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(
        of: find.byType(MetricsLineChart),
        matching: find.byType(Text),
      ),
    ))
      text.data!,
  ];

  String chartSummary(WidgetTester tester) =>
      tester.getSemantics(find.byType(MetricsLineChart)).label;

  /// The rate shown on the row of [name].
  String rowRate(WidgetTester tester, String name) {
    final texts = tester.widgetList<Text>(
      find.descendant(of: findHabitRow(name), matching: find.byType(Text)),
    );
    return texts.last.data!;
  }

  List<String> rowNames(WidgetTester tester) => [
    for (final tile in tester.widgetList<MetricsHabitRowTile>(
      find.byType(MetricsHabitRowTile),
    ))
      tile.row.habit.name,
  ];

  const weekLabels = ['Sex', 'Sáb', 'Dom', 'Seg', 'Ter', 'Qua', 'Qui'];

  group('T18: screen shell (AC7, AC11)', () {
    testWidgets('AC7: opens on Semana with the last 7 days', (tester) async {
      await seedStandard(tester);
      await pumpMetrics(tester);

      expect(find.text('Seu progresso'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MetricsScreen),
          matching: find.text('Métricas'),
        ),
        findsOneWidget,
      );
      expect(segment(tester, 'Semana').selected, isTrue);
      expect(segment(tester, 'Mês').selected, isFalse);
      expect(tileValues(tester), [
        '54%',
        'média geral',
        '+54',
        'pts vs. semana passada',
        '7',
        'check-ins',
      ]);
      expect(chartLabels(tester), weekLabels);
      expect(rowNames(tester), ['Ler', 'Correr']);
      expect(rowRate(tester, 'Ler'), '86%');
      expect(rowRate(tester, 'Correr'), '17%');
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('AC11: no habits shows the empty state; create returns', (
      tester,
    ) async {
      await pumpMetrics(tester);
      expect(find.text('Nenhum hábito ainda'), findsOneWidget);
      expect(
        find.text(
          'Comece pequeno: crie seu primeiro hábito e veja ele crescer.',
        ),
        findsOneWidget,
      );
      expect(find.byType(MetricsPeriodSelector), findsNothing);
      expect(find.byType(MetricsSummaryTiles), findsNothing);
      expect(find.byType(MetricsChartCard), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Criar hábito'));
      await settle(tester);
      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(
        GoRouterState.of(tester.element(find.byType(HabitFormScreen)))
            .matchedLocation,
        '/metrics/habits/new',
      );

      await tester.enterText(find.byType(TextField), 'Ler');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Criar hábito'));
      await settle(tester);
      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(MetricsScreen), findsOneWidget);
      expect(find.byType(MetricsPeriodSelector), findsOneWidget);

      // Created today and not checked: nothing is counted yet.
      expect(tileValues(tester), [
        '—',
        'média geral',
        '—',
        'pts vs. semana passada',
        '0',
        'check-ins',
      ]);
      expect(
        find.text('Seus dados aparecem aqui depois do primeiro dia.'),
        findsOneWidget,
      );
      expect(rowRate(tester, 'Ler'), '—');
    });

    testWidgets('AC11: only archived habits still feed the tiles', (
      tester,
    ) async {
      // Archived on 12 Oct: counts on 9, 10 and 11 Oct; done on two.
      await seed(
        tester,
        'Ler',
        archived: true,
        clock: FixedClock(DateTime(2026, 10, 12, 9)),
        checkIns: [oct(9), oct(10)],
      );
      await pumpMetrics(tester);
      expect(find.text('Nenhum hábito ativo.'), findsOneWidget);
      expect(tileValues(tester).first, '67%');
      expect(tileValues(tester)[4], '2');
    });
  });

  group('T19: switching periods (AC7)', () {
    testWidgets('Mês, Ano and back to Semana', (tester) async {
      await seedStandard(tester);
      await pumpMetrics(tester);

      await selectPeriod(tester, 'Mês');
      expect(segment(tester, 'Mês').selected, isTrue);
      expect(chartLabels(tester), [
        '07/09',
        '14/09',
        '21/09',
        '28/09',
        '05/10',
        '12/10',
      ]);
      expect(tileValues(tester), [
        '13%',
        'média geral',
        '+13',
        'pts vs. mês anterior',
        '7',
        'check-ins',
      ]);
      expect(rowRate(tester, 'Ler'), '15%');
      expect(rowRate(tester, 'Correr'), '7%');

      await selectPeriod(tester, 'Ano');
      expect(chartLabels(tester), [
        'Nov', 'Dez', 'Jan', 'Fev', 'Mar', 'Abr', //
        'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out',
      ]);
      expect(tileValues(tester), [
        '12%',
        'média geral',
        '—',
        'pts vs. ano anterior',
        '7',
        'check-ins',
      ]);
      expect(rowRate(tester, 'Ler'), '13%');

      await selectPeriod(tester, 'Semana');
      expect(chartLabels(tester), weekLabels);
      expect(tileValues(tester).first, '54%');
      expect(rowRate(tester, 'Ler'), '86%');
    });
  });

  group('T20: updates from other tabs and the insight (AC8, AC10)', () {
    Future<void> openToday(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Hoje'),
        ),
      );
      await settle(tester);
    }

    testWidgets('AC8: Today and Habit detail edits show on Metrics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await seedStandard(tester);
      await pumpMetrics(tester);
      expect(chartSummary(tester), contains('Qua 50%'));

      await openToday(tester);
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('Correr'),
            matching: find.byType(HabitCard),
          ),
          matching: find.byType(CheckToggle),
        ),
      );
      await settle(tester);
      await openMetrics(tester);
      // 8 of 14; Correr 2 of 7.
      expect(tileValues(tester).first, '57%');
      expect(tileValues(tester)[4], '8');
      expect(rowRate(tester, 'Correr'), '29%');

      // Yesterday (Wed 14 Oct) edited in Habit detail opened from Today.
      await openToday(tester);
      await openDetail(tester, 'Correr');
      final cell = find.byWidgetPredicate(
        (w) => w is RecentWeeksGridCell && w.cell.date == oct(14),
      );
      await reveal(tester, cell);
      await tester.tap(cell, warnIfMissed: false);
      await settle(tester);
      await tapBack(tester);
      await openMetrics(tester);
      expect(chartSummary(tester), contains('Qua 100%'));
      expect(tileValues(tester)[4], '9');
      handle.dispose();
    });

    testWidgets('AC8: a Friday edited in the Agenda brings the insight', (
      tester,
    ) async {
      // Fridays only; done on 5 of the 8 Fridays of the window (20 Aug –
      // 14 Oct), 9 Oct among them: 3 misses (38%), no insight.
      await seed(
        tester,
        'Treinar 30 minutos',
        schedule: Schedule.fromWeekdays(const {DateTime.friday}),
        startDate: LocalDate(2026, 8, 1),
        checkIns: [sep(4), sep(18), sep(25), oct(2), oct(9)],
      );
      await pumpMetrics(tester);
      expect(find.byType(MetricsInsightCard), findsNothing);

      await openAgenda(tester);
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is GardenDayCell && w.day.date == oct(9),
        ),
      );
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(DayDetailsRow),
          matching: find.byType(CheckToggle),
        ),
      );
      await settle(tester);

      // 4 of 8 missed: exactly 50%.
      await openMetrics(tester);
      expect(find.byType(MetricsInsightCard), findsOneWidget);
    });

    testWidgets('AC10: the habit missed most on Fridays', (tester) async {
      final start = LocalDate(2026, 8, 1);
      final missed = {sep(4), sep(11), sep(18), sep(25), oct(2), oct(9)};
      await seed(
        tester,
        'Treinar 30 minutos',
        startDate: start,
        checkIns: [
          for (var d = start; d.isBefore(today); d = d.plusDays(1))
            if (!missed.contains(d)) d,
        ],
      );
      await pumpMetrics(tester);
      expect(find.text('Ponto de atenção'), findsOneWidget);
      expect(
        find.text('“Treinar 30 minutos” é o hábito que mais escapa às sextas.'),
        findsOneWidget,
      );
      // No reminder yet: the insight suggests one (spec 006, AC17).
      expect(find.text('Que tal um lembrete nesse dia?'), findsOneWidget);

      // Give the habit a reminder through Edit.
      await tester.tap(findHabitRow('Treinar 30 minutos'));
      await settle(tester);
      await tapEdit(tester);
      final reminderSwitch = find.descendant(
        of: find.byType(ReminderField),
        matching: find.byType(Switch),
      );
      await tester.scrollUntilVisible(
        reminderSwitch,
        100,
        scrollable: find
            .descendant(
              of: find.byType(HabitFormScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(reminderSwitch);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await settle(tester);
      await tapBack(tester);

      expect(
        find.text('Que tal planejar esse dia com mais carinho?'),
        findsOneWidget,
      );
      expect(find.text('Que tal um lembrete nesse dia?'), findsNothing);
    });
  });

  group('T21: Habit detail from Metrics (AC9)', () {
    Future<void> formAction(WidgetTester tester, String label) async {
      final scrollable = find
          .descendant(
            of: find.byType(HabitFormScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text(label),
        100,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await settle(tester);
    }

    testWidgets('opens the detail; back keeps Mês; archive and undo', (
      tester,
    ) async {
      await seedStandard(tester);
      await pumpMetrics(tester);
      await selectPeriod(tester, 'Mês');

      await tester.tap(findHabitRow('Ler'));
      await settle(tester);
      expect(find.byType(HabitDetailScreen), findsOneWidget);
      final detail = tester.widget<HabitDetailScreen>(
        find.byType(HabitDetailScreen),
      );
      expect(
        GoRouterState.of(tester.element(find.byType(HabitDetailScreen)))
            .matchedLocation,
        '/metrics/habits/${detail.habitId}',
      );

      await tapBack(tester);
      expect(find.byType(MetricsScreen), findsOneWidget);
      expect(segment(tester, 'Mês').selected, isTrue);

      await tester.tap(findHabitRow('Ler'));
      await settle(tester);
      await tapEdit(tester);
      expect(
        GoRouterState.of(tester.element(find.byType(HabitFormScreen)))
            .matchedLocation,
        '/metrics/habits/${detail.habitId}/edit',
      );
      await tester.tap(find.byIcon(LucideIcons.x));
      await settle(tester);
      expect(find.byType(HabitDetailScreen), findsOneWidget);

      await tapEdit(tester);
      await formAction(tester, 'Arquivar hábito');
      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.byType(MetricsScreen), findsOneWidget);
      expect(find.text('Hábito arquivado'), findsOneWidget);
      expect(findHabitRow('Ler'), findsNothing);
      expect(segment(tester, 'Mês').selected, isTrue);

      await tester.tap(find.text('Desfazer'));
      await settle(tester);
      expect(findHabitRow('Ler'), findsOneWidget);
    });
  });

  group('T22: midnight (AC12)', () {
    Future<void> passMidnight(WidgetTester tester, FakeClock clock) async {
      clock.advance(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      await settle(tester);
    }

    testWidgets('Semana moves to the new date', (tester) async {
      final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
      // Done 9–14 Oct; today (15 Oct) unchecked.
      await seed(
        tester,
        'Ler',
        checkIns: [for (var d = 9; d <= 14; d++) oct(d)],
      );
      await pumpMetrics(tester, clock: clock);
      expect(chartLabels(tester), weekLabels);
      expect(tileValues(tester).first, '100%');

      await passMidnight(tester, clock);
      expect(chartLabels(tester), [
        'Sáb', 'Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', //
      ]);
      // 10–14 Oct done, 15 Oct missed, 16 Oct (today) not counted: 5 of 6.
      expect(tileValues(tester).first, '83%');
    });

    testWidgets('Mês moves to the next week on Monday', (tester) async {
      final clock = FakeClock(DateTime(2026, 10, 18, 23, 59));
      await seed(tester, 'Ler');
      await pumpMetrics(tester, clock: clock);
      await selectPeriod(tester, 'Mês');
      expect(chartLabels(tester).first, '07/09');

      await passMidnight(tester, clock);
      expect(chartLabels(tester).first, '14/09');
      expect(segment(tester, 'Mês').selected, isTrue);
    });
  });

  group('T23: en-US', () {
    testWidgets('Metrics shows en-US copy', (tester) async {
      final start = LocalDate(2026, 8, 1);
      final missed = {sep(4), sep(11), sep(18), sep(25), oct(2), oct(9)};
      await seed(
        tester,
        'Treinar 30 minutos',
        startDate: start,
        checkIns: [
          for (var d = start; d.isBefore(today); d = d.plusDays(1))
            if (!missed.contains(d)) d,
        ],
      );
      await pumpMetrics(tester, deviceLocale: const Locale('en', 'US'));

      for (final text in [
        'Your progress',
        'Week',
        'Month',
        'Year',
        'overall average',
        'pts vs. last week',
        'Overall performance',
        '% of habits done',
        'By habit',
        'Needs attention',
        '“Treinar 30 minutos” is the habit you miss most on Fridays.',
        'How about a reminder on that day?',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(
        find.descendant(
          of: find.byType(MetricsScreen),
          matching: find.text('Metrics'),
        ),
        findsOneWidget,
      );
      expect(chartLabels(tester), [
        'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', //
      ]);
    });
  });
}
