import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';

import '../helpers/agenda.dart';
import '../helpers/habit_detail.dart';
import '../helpers/habit_fixtures.dart';
import '../helpers/metrics.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_database.dart';

void main() {
  testWidgets('boots with an in-memory DB and a fixed clock', (tester) async {
    final db = createTestDatabase();
    final container = await pumpHabloomApp(
      tester,
      database: db,
      now: DateTime(2026, 10, 15, 9),
    );

    expect(find.text('Hoje'), findsWidgets);
    expect(find.text('Agenda'), findsWidgets);
    expect(find.text('Métricas'), findsOneWidget);
    expect(find.byType(TodayScreen), findsOneWidget);

    expect(identical(container.read(appDatabaseProvider), db), isTrue);
    final clock = container.read(clockProvider);
    expect(clock, isA<FixedClock>());
    expect(clock.today(), LocalDate(2026, 10, 15));
  });

  testWidgets('/today/habits/new opens New habit, not a detail', (
    tester,
  ) async {
    final container = await pumpHabloomApp(tester);
    unawaited(container.read(routerProvider).push(AppRoutes.newHabit));
    await settle(tester);

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.text('Novo hábito'), findsOneWidget);
    expect(find.byType(HabitDetailScreen), findsNothing);
  });

  /// The location the route of [screen] matched (pushed routes included).
  String location(WidgetTester tester, Type screen) =>
      GoRouterState.of(tester.element(find.byType(screen))).matchedLocation;

  testWidgets('/agenda/habits/new opens New habit, not a detail', (
    tester,
  ) async {
    final container = await pumpHabloomApp(tester);
    await openAgenda(tester);
    unawaited(container.read(routerProvider).push(AppRoutes.agendaNewHabit));
    await settle(tester);

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.text('Novo hábito'), findsOneWidget);
    expect(find.byType(HabitDetailScreen), findsNothing);
    expect(location(tester, HabitFormScreen), '/agenda/habits/new');
  });

  testWidgets('/agenda/habits/:id opens Habit detail; Edit stays under it', (
    tester,
  ) async {
    final db = createTestDatabase();
    final habit = (await tester.runAsync(() => seedHabit(db, name: 'Ler')))!;
    final container = await pumpHabloomApp(tester, database: db);
    await openAgenda(tester);
    unawaited(
      container
          .read(routerProvider)
          .push(AppRoutes.agendaHabitDetail(habit.id)),
    );
    await settle(tester);

    expect(find.byType(HabitDetailScreen), findsOneWidget);
    expect(location(tester, HabitDetailScreen), '/agenda/habits/${habit.id}');

    await tapEdit(tester);
    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(
      location(tester, HabitFormScreen),
      '/agenda/habits/${habit.id}/edit',
    );
  });

  testWidgets('Edit from a /today detail lands on /today/habits/:id/edit', (
    tester,
  ) async {
    final db = createTestDatabase();
    final habit = (await tester.runAsync(() => seedHabit(db, name: 'Ler')))!;
    await pumpHabloomApp(tester, database: db);
    await openDetail(tester, 'Ler');
    expect(
      location(tester, HabitDetailScreen),
      AppRoutes.habitDetail(habit.id),
    );

    await tapEdit(tester);
    expect(location(tester, HabitFormScreen), AppRoutes.editHabit(habit.id));
  });

  testWidgets('/metrics/habits/new opens New habit, not a detail', (
    tester,
  ) async {
    final container = await pumpHabloomApp(tester);
    await openMetrics(tester);
    unawaited(container.read(routerProvider).push(AppRoutes.metricsNewHabit));
    await settle(tester);

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.text('Novo hábito'), findsOneWidget);
    expect(find.byType(HabitDetailScreen), findsNothing);
    expect(location(tester, HabitFormScreen), '/metrics/habits/new');
  });

  testWidgets('/metrics/habits/:id opens Habit detail; Edit stays under it', (
    tester,
  ) async {
    final db = createTestDatabase();
    final habit = (await tester.runAsync(() => seedHabit(db, name: 'Ler')))!;
    final container = await pumpHabloomApp(tester, database: db);
    await openMetrics(tester);
    unawaited(
      container
          .read(routerProvider)
          .push(AppRoutes.metricsHabitDetail(habit.id)),
    );
    await settle(tester);

    expect(find.byType(HabitDetailScreen), findsOneWidget);
    expect(location(tester, HabitDetailScreen), '/metrics/habits/${habit.id}');

    await tapEdit(tester);
    expect(
      location(tester, HabitFormScreen),
      '/metrics/habits/${habit.id}/edit',
    );
  });
}
