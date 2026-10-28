import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/agenda_screen.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/day_details_card.dart';
import 'package:habloom/features/habits/presentation/widgets/flowered_days_banner.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/features/habits/presentation/widgets/recent_weeks_grid_card.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';

import '../../../helpers/agenda.dart';
import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_detail.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/haptics.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  // Thursday 2026-10-15 is the default test date.
  final today = LocalDate(2026, 10, 15);
  LocalDate oct(int day) => LocalDate(2026, 10, day);
  LocalDate sep(int day) => LocalDate(2026, 9, day);

  setUp(() => db = createTestDatabase());

  /// Pumps the app on a 412 dp wide view tall enough to build the whole
  /// Agenda, and opens the Agenda tab.
  Future<ProviderContainer> pumpAgenda(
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
    await openAgenda(tester);
    return container;
  }

  Future<Habit> seed(
    WidgetTester tester,
    String name, {
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    bool archived = false,
    Clock? clock,
    List<LocalDate> checkIns = const [],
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

  /// The live and deleted check-in rows for [date].
  Future<List<CheckInRow>> rowsOn(WidgetTester tester, LocalDate date) async =>
      (await tester.runAsync(
        () =>
            (db.select(db.checkIns)
                  ..where((c) => c.date.equalsValue(date))
                  ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
                .get(),
      ))!;

  Future<List<CheckInRow>> allRows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.checkIns).get()))!;

  GardenDayCell cell(WidgetTester tester, LocalDate date) =>
      tester.widget<GardenDayCell>(findDayCell(date));

  Future<void> tapDay(WidgetTester tester, LocalDate date) async {
    await tester.tap(findDayCell(date));
    await settle(tester);
  }

  Future<void> tapButton(WidgetTester tester, String tooltip) async {
    await tester.tap(find.byTooltip(tooltip));
    await settle(tester);
  }

  IconButton monthButton(WidgetTester tester, String tooltip) => tester.widget(
    find.ancestor(
      of: find.byTooltip(tooltip),
      matching: find.byType(IconButton),
    ),
  );

  List<DayDetailsRow> rows(WidgetTester tester) =>
      tester.widgetList<DayDetailsRow>(find.byType(DayDetailsRow)).toList();

  List<String> rowNames(WidgetTester tester) => [
    for (final row in rows(tester)) row.row.habit.name,
  ];

  Finder rowOf(String name) => find.byWidgetPredicate(
    (w) => w is DayDetailsRow && w.row.habit.name == name,
  );

  Finder circleOf(String name) =>
      find.descendant(of: rowOf(name), matching: find.byType(CheckCircle));

  Finder toggleOf(String name) =>
      find.descendant(of: rowOf(name), matching: find.byType(CheckToggle));

  group('T18: screen shell (AC5, AC6, AC15)', () {
    testWidgets('AC5: current month, today selected, past levels', (
      tester,
    ) async {
      await seed(tester, 'Ler', checkIns: [oct(13), oct(14)]);
      await seed(tester, 'Correr', checkIns: [oct(14)]);
      await pumpAgenda(tester);

      expect(find.byType(AgendaScreen), findsOneWidget);
      expect(find.text('Outubro de 2026'), findsOneWidget);
      expect(cell(tester, today).selected, isTrue);
      expect(cell(tester, today).day.isToday, isTrue);
      expect(cell(tester, oct(12)).day.level, GardenLevel.soil);
      expect(cell(tester, oct(13)).day.level, GardenLevel.leaves);
      expect(cell(tester, oct(14)).day.level, GardenLevel.flower);
      for (var day = 16; day <= 31; day++) {
        expect(cell(tester, oct(day)).day.level, isNull);
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('AC6: browse back to August, not before nor past October', (
      tester,
    ) async {
      await seed(
        tester,
        'Old',
        startDate: LocalDate(2026, 8, 10),
        archived: true,
      );
      await seed(tester, 'Ler');
      await pumpAgenda(tester);

      expect(monthButton(tester, 'Próximo mês').onPressed, isNull);
      await tapButton(tester, 'Mês anterior');
      expect(find.text('Setembro de 2026'), findsOneWidget);
      await tapButton(tester, 'Mês anterior');
      expect(find.text('Agosto de 2026'), findsOneWidget);
      expect(monthButton(tester, 'Mês anterior').onPressed, isNull);
      expect(monthButton(tester, 'Próximo mês').onPressed, isNotNull);
    });

    testWidgets('AC6: with no habits both buttons are disabled', (
      tester,
    ) async {
      await pumpAgenda(tester);
      expect(monthButton(tester, 'Mês anterior').onPressed, isNull);
      expect(monthButton(tester, 'Próximo mês').onPressed, isNull);
    });

    testWidgets('AC15: empty state opens New habit under /agenda', (
      tester,
    ) async {
      await pumpAgenda(tester);
      expect(find.text('Nenhum hábito ainda'), findsOneWidget);
      expect(
        find.text(
          'Comece pequeno: crie seu primeiro hábito e veja ele crescer.',
        ),
        findsOneWidget,
      );
      expect(find.byType(FloweredDaysBanner), findsNothing);
      expect(cell(tester, today).day.level, GardenLevel.soil);
      expect(cell(tester, today).day.progress.total, 0);

      await tester.tap(find.widgetWithText(FilledButton, 'Criar hábito'));
      await settle(tester);
      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(
        GoRouterState.of(tester.element(find.byType(HabitFormScreen)))
            .matchedLocation,
        '/agenda/habits/new',
      );

      await tester.enterText(find.byType(TextField), 'Ler');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Criar hábito'));
      await settle(tester);
      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(AgendaScreen), findsOneWidget);
      expect(cell(tester, today).day.level, GardenLevel.soil);
      expect(cell(tester, today).day.progress.total, 1);
      expect(find.byType(FloweredDaysBanner), findsOneWidget);
    });
  });

  group('T19: day details (AC7, AC10, AC11)', () {
    testWidgets('AC7: a past day with 3 of 5 done', (tester) async {
      for (final (name, done) in [
        ('A', true),
        ('B', false),
        ('C', true),
        ('D', true),
        ('E', false),
      ]) {
        await seed(tester, name, checkIns: [if (done) oct(14)]);
      }
      await pumpAgenda(tester);
      await tapDay(tester, oct(14));

      expect(find.text('Quarta, 14 de outubro'), findsOneWidget);
      expect(find.text('3 de 5'), findsOneWidget);
      expect(rowNames(tester), ['A', 'B', 'C', 'D', 'E']);
      expect(
        [
          for (final name in ['A', 'B', 'C', 'D', 'E'])
            tester.widget<CheckCircle>(circleOf(name)).checked,
        ],
        [true, false, true, true, false],
      );
      for (final name in ['B', 'E']) {
        expect(
          tester
              .widget<Text>(
                find.descendant(of: rowOf(name), matching: find.text(name)),
              )
              .style
              ?.color,
          AppColors.textSecondary,
        );
      }
    });

    testWidgets('AC10: future dates list the scheduled habits', (tester) async {
      await seed(tester, 'Daily');
      await seed(
        tester,
        'MWF',
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      );
      await seed(tester, 'Old', archived: true);
      await pumpAgenda(tester);

      await tapDay(tester, oct(20)); // Tuesday
      expect(find.text('1 programado'), findsOneWidget);
      expect(rowNames(tester), ['Daily']);
      expect(find.byType(CheckToggle), findsNothing);
      expect(find.text('Toque no círculo para marcar'), findsNothing);

      await tapDay(tester, oct(21)); // Wednesday
      expect(find.text('2 programados'), findsOneWidget);
      expect(rowNames(tester), ['Daily', 'MWF']);
    });

    testWidgets('AC11: archived on the 10th counts before it only', (
      tester,
    ) async {
      final habit = await seed(
        tester,
        'Ler',
        archived: true,
        clock: FixedClock(DateTime(2026, 10, 10, 9)),
      );
      await seed(tester, 'Correr');
      final container = await pumpAgenda(tester);

      await tapDay(tester, oct(9));
      expect(rowNames(tester), ['Ler', 'Correr']);
      expect(
        find.descendant(of: rowOf('Ler'), matching: find.text('Arquivado')),
        findsOneWidget,
      );
      expect(toggleOf('Ler'), findsNothing);
      expect(toggleOf('Correr'), findsOneWidget);

      await tapDay(tester, oct(10));
      expect(rowNames(tester), ['Correr']);

      await tester.runAsync(
        () => container.read(habitActionsProvider.notifier).restore(habit.id),
      );
      await settle(tester);
      expect(rowNames(tester), ['Ler', 'Correr']);
      expect(find.text('Arquivado'), findsNothing);
    });

    testWidgets('another month selects nothing; back selects today', (
      tester,
    ) async {
      await seed(tester, 'Ler', startDate: sep(1));
      await pumpAgenda(tester);

      await tapButton(tester, 'Mês anterior');
      expect(
        find.text('Toque em um dia para ver seus hábitos.'),
        findsOneWidget,
      );
      expect(
        tester
            .widgetList<GardenDayCell>(find.byType(GardenDayCell))
            .where((c) => c.selected),
        isEmpty,
      );

      await tapButton(tester, 'Próximo mês');
      expect(cell(tester, today).selected, isTrue);
      expect(find.text('Hoje, 15 de outubro'), findsOneWidget);
    });
  });

  group('T20: toggling and the banner (AC8, AC9, AC13)', () {
    testWidgets('AC8: yesterday from the Agenda updates everything', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await seed(tester, 'Ler', checkIns: [oct(14)]);
      await seed(tester, 'Correr');
      await pumpAgenda(tester);
      expect(find.text('Nenhum dia florido em outubro ainda'), findsOneWidget);

      await tapDay(tester, oct(14));
      expect(find.text('1 de 2'), findsOneWidget);
      expect(cell(tester, oct(14)).day.level, GardenLevel.leaves);

      await tester.tap(toggleOf('Correr'));
      await settle(tester);

      final live = await rowsOn(tester, oct(14));
      expect(live.where((r) => r.deletedAt == null), hasLength(2));
      expect(find.text('2 de 2'), findsOneWidget);
      expect(cell(tester, oct(14)).day.level, GardenLevel.flower);
      expect(find.text('1 dia florido em outubro'), findsOneWidget);
      expect(haptics, ['HapticFeedbackType.lightImpact']);

      // Habit detail opened from the row shows 14 Oct done.
      await tester.tap(
        find.descendant(of: rowOf('Correr'), matching: find.text('Correr')),
      );
      await settle(tester);
      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(
        tester
            .widget<RecentWeeksGridCell>(
              find.byWidgetPredicate(
                (w) => w is RecentWeeksGridCell && w.cell.date == oct(14),
              ),
            )
            .cell
            .state,
        DayCellState.done,
      );
      await tapBack(tester);

      // Today shows the new streak: both habits done yesterday.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Hoje'),
        ),
      );
      await settle(tester);
      expect(find.text('1 dia seguido'), findsNWidgets(2));

      await openAgenda(tester);
      await tester.tap(toggleOf('Correr'));
      await settle(tester);
      final correr = (await rowsOn(tester, oct(14))).last;
      expect(correr.deletedAt, isNotNull);
      expect(find.text('1 de 2'), findsOneWidget);
    });

    testWidgets('AC9: dates outside the window write nothing', (tester) async {
      await seed(tester, 'Ler');
      await seed(
        tester,
        'Old',
        archived: true,
        clock: FixedClock(DateTime(2026, 10, 10, 9)),
      );
      await pumpAgenda(tester);

      for (final (date, name) in [
        (oct(7), 'Ler'),
        (oct(16), 'Ler'),
        (oct(5), 'Old'),
      ]) {
        await tapDay(tester, date);
        expect(toggleOf(name), findsNothing, reason: '$date');
        await tester.tap(circleOf(name), warnIfMissed: false);
        await settle(tester);
      }
      expect(await allRows(tester), isEmpty);

      await tapDay(tester, oct(8));
      expect(toggleOf('Ler'), findsOneWidget);
    });

    testWidgets('AC13: the banner counts flower dates of the shown month', (
      tester,
    ) async {
      await seed(
        tester,
        'Ler',
        startDate: sep(1),
        checkIns: [
          sep(3),
          sep(4),
          for (final day in [1, 2, 3, 5, 8, 13, 15]) oct(day),
        ],
      );
      await pumpAgenda(tester);
      expect(find.text('7 dias floridos em outubro'), findsOneWidget);

      await tapButton(tester, 'Mês anterior');
      expect(find.text('2 dias floridos em setembro'), findsOneWidget);
    });
  });

  group('T21: Habit detail from the Agenda (AC12)', () {
    Future<void> openRow(WidgetTester tester, String name) async {
      await tester.tap(
        find.descendant(of: rowOf(name), matching: find.text(name)),
      );
      await settle(tester);
    }

    testWidgets('back returns to the same month and day', (tester) async {
      await seed(tester, 'Ler', startDate: sep(1));
      await pumpAgenda(tester);
      await tapButton(tester, 'Mês anterior');
      await tapDay(tester, sep(20));
      await openRow(tester, 'Ler');

      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(
        tester
            .widget<HabitDetailScreen>(find.byType(HabitDetailScreen))
            .habitId,
        isNotEmpty,
      );

      await tapEdit(tester);
      expect(find.byType(HabitFormScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Fechar'));
      await settle(tester);
      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(HabitDetailScreen), findsOneWidget);

      await tapBack(tester);
      expect(find.byType(AgendaScreen), findsOneWidget);
      expect(find.text('Setembro de 2026'), findsOneWidget);
      expect(cell(tester, sep(20)).selected, isTrue);
      expect(find.text('Domingo, 20 de setembro'), findsOneWidget);
    });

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

    testWidgets('archive comes back with the notice; undo restores', (
      tester,
    ) async {
      final habit = await seed(tester, 'Ler', startDate: sep(1));
      await pumpAgenda(tester);
      await tapButton(tester, 'Mês anterior');
      await tapDay(tester, sep(20));
      await openRow(tester, 'Ler');
      await tapEdit(tester);
      await formAction(tester, 'Arquivar hábito');

      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.byType(AgendaScreen), findsOneWidget);
      expect(find.text('Hábito arquivado'), findsOneWidget);
      // Archived today, so it still counts on 20 Sep, now read-only.
      expect(find.text('Arquivado'), findsOneWidget);

      await tester.tap(find.text('Desfazer'));
      await settle(tester);
      final row = (await tester.runAsync(
        () => (db.select(
          db.habits,
        )..where((h) => h.id.equals(habit.id))).getSingle(),
      ))!;
      expect(row.archivedAt, isNull);
    });

    testWidgets('delete removes the habit from the day details', (
      tester,
    ) async {
      await seed(tester, 'Ler', startDate: sep(1));
      await seed(tester, 'Correr', startDate: sep(1));
      await pumpAgenda(tester);
      await tapButton(tester, 'Mês anterior');
      await tapDay(tester, sep(20));
      await openRow(tester, 'Ler');
      await tapEdit(tester);
      await formAction(tester, 'Excluir hábito');
      await tester.tap(find.text('Excluir'));
      await settle(tester);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(AgendaScreen), findsOneWidget);
      expect(find.text('Setembro de 2026'), findsOneWidget);
      expect(rowNames(tester), ['Correr']);
    });
  });

  group('T22: midnight (AC14)', () {
    testWidgets('today, its level and the window follow the date', (
      tester,
    ) async {
      final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
      await seed(tester, 'Ler', checkIns: [today]);
      await seed(tester, 'Correr');
      await pumpAgenda(tester, clock: clock);
      expect(cell(tester, today).day.isToday, isTrue);
      expect(
        rows(tester).singleWhere((r) => r.row.habit.name == 'Correr').row.state,
        AgendaRowState.pending,
      );

      clock.advance(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      await settle(tester);

      expect(cell(tester, oct(16)).day.isToday, isTrue);
      expect(cell(tester, today).day.isToday, isFalse);
      expect(cell(tester, today).day.level, GardenLevel.leaves);
      // The selected date stays 15 Oct, now a past day.
      expect(cell(tester, today).selected, isTrue);
      expect(
        rows(tester).singleWhere((r) => r.row.habit.name == 'Correr').row.state,
        AgendaRowState.missed,
      );
      expect(find.text('Outubro de 2026'), findsOneWidget);

      await tapDay(tester, oct(16));
      expect(cell(tester, oct(16)).day.level, GardenLevel.soil);
      expect(find.byType(CheckToggle), findsNWidgets(2));

      await tapDay(tester, oct(8));
      expect(find.byType(CheckToggle), findsNothing);
    });

    testWidgets('at the end of the month the month stays; next enables', (
      tester,
    ) async {
      final clock = FakeClock(DateTime(2026, 10, 31, 23, 59));
      await seed(tester, 'Ler');
      await pumpAgenda(tester, clock: clock);
      expect(monthButton(tester, 'Próximo mês').onPressed, isNull);

      clock.advance(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      await settle(tester);

      expect(find.text('Outubro de 2026'), findsOneWidget);
      expect(monthButton(tester, 'Próximo mês').onPressed, isNotNull);
      await tapButton(tester, 'Próximo mês');
      expect(find.text('Novembro de 2026'), findsOneWidget);
      expect(cell(tester, LocalDate(2026, 11, 1)).selected, isTrue);
    });
  });

  group('T23: en-US', () {
    testWidgets('the Agenda shows en-US copy', (tester) async {
      for (final (name, done) in [
        ('A', true),
        ('B', false),
        ('C', true),
        ('D', true),
        ('E', false),
      ]) {
        await seed(
          tester,
          name,
          checkIns: [
            if (done) oct(14),
            for (final day in [1, 2, 3, 5, 6, 7, 8]) oct(day),
          ],
        );
      }
      final handle = tester.ensureSemantics();
      await pumpAgenda(tester, deviceLocale: const Locale('en', 'US'));

      expect(find.text('Your habit garden'), findsOneWidget);
      expect(find.text('October 2026'), findsOneWidget);
      expect(find.byTooltip('Previous month'), findsOneWidget);
      expect(find.byTooltip('Next month'), findsOneWidget);
      for (final label in ['Soil', 'Sprout', 'Leaves', 'Flower']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('7 days in bloom in October'), findsOneWidget);
      expect(
        tester.getSemantics(findDayCell(oct(14))).label,
        'Wednesday, October 14: 3 of 5 habits, leaves',
      );
      expect(find.text('Today, October 15'), findsOneWidget);
      expect(find.text('Tap the circle to mark'), findsOneWidget);
      handle.dispose();
    });
  });
}
