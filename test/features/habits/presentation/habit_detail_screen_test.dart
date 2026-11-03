import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/at_risk_notice.dart';
import 'package:habloom/features/habits/presentation/widgets/detail_streak_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_section.dart';
import 'package:habloom/features/habits/presentation/widgets/recent_weeks_grid_card.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:habloom/features/habits/presentation/widgets/shield_card.dart';
import 'package:habloom/features/habits/presentation/widgets/stat_tiles.dart';
import 'package:habloom/features/habits/presentation/widgets/weekly_done_chart_card.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_detail.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/haptics.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/scrolling.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  // Thursday 2026-10-15 is the default test date.
  final today = LocalDate(2026, 10, 15);
  LocalDate oct(int day) => LocalDate(2026, 10, day);

  setUp(() => db = createTestDatabase());

  /// [pumpHabloomApp] on a 412 dp wide view tall enough to build the whole
  /// detail, so its cells can be inspected without scrolling.
  Future<ProviderContainer> pumpTall(
    WidgetTester tester, {
    Locale deviceLocale = const Locale('pt', 'BR'),
    Clock? clock,
    AppDatabase? database,
  }) {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return pumpHabloomApp(
      tester,
      deviceLocale: deviceLocale,
      clock: clock,
      database: database,
    );
  }

  Future<Habit> seed(
    WidgetTester tester,
    String name, {
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    bool archived = false,
    List<LocalDate> checkIns = const [],
    LocalTime? reminderTime,
  }) async => (await tester.runAsync(() async {
    final habit = await seedHabit(
      db,
      name: name,
      icon: HabitIcon.reading,
      schedule: schedule,
      startDate: startDate,
      archived: archived,
      reminderTime: reminderTime,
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

  Finder cellOn(LocalDate date) => find.byWidgetPredicate(
    (w) => w is RecentWeeksGridCell && w.cell.date == date,
  );

  RecentWeeksGridCell cellWidget(WidgetTester tester, LocalDate date) =>
      tester.widget<RecentWeeksGridCell>(cellOn(date));

  Finder barOf(LocalDate monday) => find.byWidgetPredicate(
    (w) => w is WeeklyDoneBar && w.week.monday == monday,
  );

  Future<void> tapCell(WidgetTester tester, LocalDate date) async {
    await reveal(tester, cellOn(date));
    await tester.tap(cellOn(date), warnIfMissed: false);
    await settle(tester);
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byType(DetailStreakCard),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  group('T17: shell and route', () {
    testWidgets('the route shows the header, back and "Editar"', (
      tester,
    ) async {
      final habit = await seed(tester, 'Ler');
      final container = await pumpTall(tester, database: db);
      unawaited(
        container.read(routerProvider).push(AppRoutes.habitDetail(habit.id)),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await settle(tester);

      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(HabitDetailScreen),
            matching: find.byType(HabitIconTile),
          ),
        ),
        const Size.square(56),
      );
      expect(find.text('Ler'), findsOneWidget);
      expect(find.text('Todos os dias'), findsOneWidget);
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Arquivado'), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('a Mon/Wed/Fri habit shows "Seg, Qua, Sex"', (tester) async {
      await seed(tester, 'Ler');
      await seed(
        tester,
        'Correr',
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      );
      final container = await pumpTall(tester, database: db);
      final correr = (await tester.runAsync(() => db.select(db.habits).get()))!
          .firstWhere((h) => h.name == 'Correr');
      unawaited(
        container.read(routerProvider).push(AppRoutes.habitDetail(correr.id)),
      );
      await settle(tester);
      expect(find.text('Seg, Qua, Sex'), findsOneWidget);
    });

    testWidgets('back returns to Today', (tester) async {
      await seed(tester, 'Ler');
      await pumpTall(tester, database: db);
      await openDetail(tester, 'Ler');
      await tapBack(tester);
      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    for (final (description, navigate) in [
      ('pushed', (GoRouter r, String path) => unawaited(r.push(path))),
      ('opened directly', (GoRouter r, String path) => r.go(path)),
    ]) {
      testWidgets('AC2: a stale route ($description) lands on Today', (
        tester,
      ) async {
        final container = await pumpTall(tester, database: db);
        navigate(
          container.read(routerProvider),
          AppRoutes.habitDetail('missing'),
        );
        await settle(tester);
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(find.byType(HabitDetailScreen), findsNothing);
        expect(find.byType(TodayScreen), findsOneWidget);
      });
    }
  });

  group('T18: Edit from the detail', () {
    testWidgets('AC2: rename and save returns to the detail', (tester) async {
      await seed(tester, 'Ler');
      await pumpTall(tester, database: db);
      await openDetail(tester, 'Ler');
      await tapEdit(tester);

      expect(find.byType(HabitFormScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Ler mais');
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await settle(tester);

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(find.text('Ler mais'), findsOneWidget);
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

    testWidgets('AC2: archive returns to Today with the notice', (
      tester,
    ) async {
      await seed(tester, 'Ler');
      await seed(tester, 'Correr');
      await pumpTall(tester, database: db);
      await openDetail(tester, 'Ler');
      await tapEdit(tester);
      await formAction(tester, 'Arquivar hábito');

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.text('Hábito arquivado'), findsOneWidget);
      expect(find.text('Desfazer'), findsOneWidget);
    });

    testWidgets('AC2: delete returns to Today once', (tester) async {
      await seed(tester, 'Ler');
      await seed(tester, 'Correr');
      await pumpTall(tester, database: db);
      await openDetail(tester, 'Ler');
      await tapEdit(tester);
      await formAction(tester, 'Excluir hábito');
      await tester.tap(find.text('Excluir'));
      await settle(tester);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(
        [
          for (final c in tester.widgetList<HabitCard>(find.byType(HabitCard)))
            c.habit.name,
        ],
        ['Correr'],
      );
    });
  });

  group('T19: body and past-day toggle', () {
    testWidgets('the cards come in order', (tester) async {
      await seed(tester, 'Ler', checkIns: [oct(12), oct(13)]);
      await pumpTall(tester, database: db);
      await openDetail(tester, 'Ler');

      final listView = tester.widget<ListView>(
        find.descendant(
          of: find.byType(HabitDetailScreen),
          matching: find.byType(ListView),
        ),
      );
      const cards = [
        DetailStreakCard,
        AtRiskNotice,
        ShieldCard,
        StatTiles,
        RecentWeeksGridCard,
        WeeklyDoneChartCard,
      ];
      final types = [
        for (final child
            in (listView.childrenDelegate as SliverChildListDelegate).children)
          if (cards.contains(child.runtimeType)) child.runtimeType,
      ];
      expect(types, cards);
    });

    testWidgets('AC5: the same at-risk notice as Today; check-in clears it', (
      tester,
    ) async {
      await seed(tester, 'Ler', checkIns: [oct(12), oct(13)]);
      await pumpTall(tester, database: db);
      const notice =
          'Sequência em risco: faça hoje para não perder seus 2 dias.';
      expect(find.text(notice), findsOneWidget);

      await openDetail(tester, 'Ler');
      expect(find.text(notice), findsOneWidget);

      await tapCell(tester, today);
      expect(find.text(notice), findsNothing);
      expect(find.byType(AtRiskNotice), findsNothing);
    });

    testWidgets('AC10: marking and unmarking a past day', (tester) async {
      final haptics = recordHaptics(tester);
      await seed(tester, 'Ler', checkIns: [oct(13), oct(14)]);
      await pumpTall(tester, database: db);
      await openDetail(tester, 'Ler');

      expect(find.text('2 dias'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(cellWidget(tester, oct(12)).cell.state, DayCellState.missed);
      expect(tester.widget<WeeklyDoneBar>(barOf(oct(12))).week.done, 2);

      await tapCell(tester, oct(12));

      final rows = await rowsOn(tester, oct(12));
      expect(rows.single.deletedAt, isNull);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(cellWidget(tester, oct(12)).cell.state, DayCellState.done);
      expect(tester.widget<WeeklyDoneBar>(barOf(oct(12))).week.done, 3);
      await scrollToTop(tester);
      expect(find.text('3 dias'), findsOneWidget);
      expect(find.text('vezes feito'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(StatTiles), matching: find.text('3')),
        findsOneWidget,
      );

      await tapCell(tester, oct(12));
      expect((await rowsOn(tester, oct(12))).single.deletedAt, isNotNull);
      expect(cellWidget(tester, oct(12)).cell.state, DayCellState.missed);

      // Mark it again, then Today shows the new streak.
      await tapCell(tester, oct(12));
      await scrollToTop(tester);
      await tapBack(tester);
      expect(find.text('3 dias seguidos'), findsOneWidget);
    });

    testWidgets('AC11: dates outside the window write nothing', (tester) async {
      await seed(tester, 'Ler');
      // Starts on Monday 2026-10-12.
      await seed(
        tester,
        'Correr',
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
        startDate: oct(12),
      );
      await pumpTall(tester, database: db);

      await openDetail(tester, 'Ler');
      for (final date in [oct(7), oct(16)]) {
        expect(cellWidget(tester, date).editable, isFalse, reason: '$date');
        await tapCell(tester, date);
      }
      await scrollToTop(tester);
      await tapBack(tester);

      await revealAndTap(tester, find.text('Outros dias (1)'));
      await revealAndTap(
        tester,
        find.descendant(
          of: find.byType(HabitSection),
          matching: find.text('Correr'),
        ),
      );
      await settle(tester);
      // Friday before the start date; Tuesday not scheduled.
      for (final date in [oct(9), oct(13)]) {
        expect(cellWidget(tester, date).editable, isFalse, reason: '$date');
        await tapCell(tester, date);
      }
      expect(cellWidget(tester, oct(12)).editable, isTrue);

      expect(await allRows(tester), isEmpty);
    });
  });

  group('T20: midnight', () {
    testWidgets('AC12: today, the window and the streak follow the date', (
      tester,
    ) async {
      final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
      await seed(tester, 'Ler', checkIns: [oct(14), today]);
      await pumpTall(tester, database: db, clock: clock);
      await openDetail(tester, 'Ler');

      expect(find.text('2 dias'), findsOneWidget);
      expect(cellWidget(tester, oct(8)).editable, isTrue);
      expect(cellWidget(tester, today).cell.isToday, isTrue);

      clock.advance(const Duration(minutes: 2));
      await tester.pump(const Duration(minutes: 2));
      await settle(tester);

      final friday = oct(16);
      expect(cellWidget(tester, friday).cell.isToday, isTrue);
      expect(cellWidget(tester, friday).cell.state, DayCellState.pending);
      expect(cellWidget(tester, today).cell.isToday, isFalse);
      expect(cellWidget(tester, today).cell.state, DayCellState.done);
      expect(cellWidget(tester, oct(8)).editable, isFalse);
      expect(cellWidget(tester, friday).editable, isTrue);
      // 2026-10-15 is now a past done day: still 2, not at risk.
      expect(find.text('2 dias'), findsOneWidget);
      expect(find.byType(AtRiskNotice), findsNothing);
    });

    testWidgets('a tap on a cell that just left the window is swallowed', (
      tester,
    ) async {
      final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
      await seed(tester, 'Ler');
      await pumpTall(tester, database: db, clock: clock);
      await openDetail(tester, 'Ler');
      await reveal(tester, cellOn(oct(8)));
      expect(cellWidget(tester, oct(8)).editable, isTrue);

      // The clock passes midnight before the grid rebuilds.
      clock.advance(const Duration(minutes: 2));
      await tester.tap(cellOn(oct(8)));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(await allRows(tester), isEmpty);
    });
  });

  group('T21: archived habit', () {
    testWidgets('AC14: read-only, history still shown', (tester) async {
      await seed(
        tester,
        'Violão',
        archived: true,
        checkIns: [oct(13), oct(14)],
      );
      await pumpTall(tester, database: db);
      final before = await allRows(tester);

      await revealAndTap(tester, find.text('Arquivados (1)'));
      await revealAndTap(
        tester,
        find.descendant(
          of: find.byType(HabitSection),
          matching: find.text('Violão'),
        ),
      );
      await settle(tester);

      expect(find.text('Arquivado'), findsOneWidget);
      expect(find.text('2 dias'), findsOneWidget);
      expect(find.text('Escudo nível 1 ativo'), findsOneWidget);
      final cells = tester.widgetList<RecentWeeksGridCell>(
        find.byType(RecentWeeksGridCell),
      );
      expect(cells.where((c) => c.editable), isEmpty);
      expect(
        cells.where((c) => c.cell.state == DayCellState.done),
        hasLength(2),
      );
      expect(tester.widget<WeeklyDoneBar>(barOf(oct(12))).week.done, 2);

      for (final date in [today, oct(12)]) {
        await tapCell(tester, date);
      }
      expect(await allRows(tester), before);
    });
  });

  group('spec 006: reminder in the subtitle (AC16)', () {
    final mwf = Schedule.fromWeekdays(const {1, 3, 5});

    Future<void> open(WidgetTester tester, Habit habit) async {
      final container = await pumpTall(tester, database: db);
      unawaited(
        container.read(routerProvider).push(AppRoutes.habitDetail(habit.id)),
      );
      await settle(tester);
    }

    testWidgets('Mon/Wed/Fri at 07:30', (tester) async {
      final habit = await seed(
        tester,
        'Ler',
        schedule: mwf,
        reminderTime: const LocalTime(7, 30),
      );
      await open(tester, habit);
      expect(find.text('Seg, Qua, Sex · lembrete às 07:30'), findsOneWidget);
    });

    testWidgets('without a reminder: the schedule only', (tester) async {
      final habit = await seed(tester, 'Ler', schedule: mwf);
      await open(tester, habit);
      expect(find.text('Seg, Qua, Sex'), findsOneWidget);
      expect(find.textContaining('lembrete'), findsNothing);
    });

    testWidgets('archived: "Arquivado" and no reminder part', (tester) async {
      final habit = await seed(
        tester,
        'Ler',
        schedule: mwf,
        archived: true,
        reminderTime: const LocalTime(7, 30),
      );
      await open(tester, habit);
      expect(find.text('Arquivado'), findsOneWidget);
      expect(find.text('Seg, Qua, Sex'), findsOneWidget);
      expect(find.textContaining('lembrete'), findsNothing);
    });

    testWidgets('a reminder set from Edit shows on return', (tester) async {
      final habit = await seed(tester, 'Ler', schedule: mwf);
      await open(tester, habit);
      await tapEdit(tester);

      final reminderSwitch = find.descendant(
        of: find.byType(ReminderField),
        matching: find.byType(Switch),
      );
      // The tall view builds the whole form.
      await tester.tap(reminderSwitch);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await settle(tester);

      expect(find.text('Seg, Qua, Sex · lembrete às 08:00'), findsOneWidget);
    });
  });

  testWidgets('en-US: the subtitle in the 12-hour device format (spec 006)', (
    tester,
  ) async {
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = false;
    addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
    final habit = await seed(
      tester,
      'Read',
      schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      reminderTime: const LocalTime(7, 30),
    );
    final container = await pumpTall(
      tester,
      database: db,
      deviceLocale: const Locale('en', 'US'),
    );
    unawaited(
      container.read(routerProvider).push(AppRoutes.habitDetail(habit.id)),
    );
    await settle(tester);
    expect(find.text('Mon, Wed, Fri · reminder at 7:30 AM'), findsOneWidget);
  });

  testWidgets('T23: the detail shows en-US copy', (tester) async {
    final handle = tester.ensureSemantics();
    await seed(tester, 'Read', checkIns: [oct(14)]);
    await pumpTall(
      tester,
      database: db,
      deviceLocale: const Locale('en', 'US'),
    );
    await openDetail(tester, 'Read');

    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Every day'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('in a row · best: 1 day'), findsOneWidget);
    expect(find.text('Shield level 1 active'), findsOneWidget);
    expect(find.text('completion'), findsOneWidget);
    await reveal(tester, find.text('Last 6 weeks'));
    expect(
      tester.getSemantics(cellOn(oct(14))),
      matchesSemantics(
        label: 'Wednesday, October 14: done',
        hint: 'Tap to unmark',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(oct(13))),
      matchesSemantics(
        label: 'Tuesday, October 13: missed',
        hint: 'Tap to mark',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await reveal(tester, find.text('Days done per week'));
    expect(find.text('10/12'), findsOneWidget);
    expect(
      tester.getSemantics(barOf(oct(12))),
      matchesSemantics(label: 'Week of 10/12: 1 day done'),
    );
    handle.dispose();
  });
}
