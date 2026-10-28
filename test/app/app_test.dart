import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';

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
}
