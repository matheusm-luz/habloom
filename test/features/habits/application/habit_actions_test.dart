import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';

import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  // Thursday.
  final today = LocalDate(2026, 10, 15);

  setUp(() {
    db = createTestDatabase();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 10, 15, 9))),
        todayProvider.overrideWith((ref) => Stream.value(today)),
      ],
    );
  });
  tearDown(() => db.close());

  HabitActions actions() => container.read(habitActionsProvider.notifier);

  List<String> names(List<Habit> habits) => [for (final h in habits) h.name];

  Future<TodaySections> sectionsWhere(bool Function(TodaySections) test) =>
      waitForData(container, todaySectionsProvider, test);

  Future<List<String>> storedOrder() async =>
      names(await container.read(habitRepositoryProvider).watchAll().first);

  test('archive moves the habit to archived, restore brings it back', () async {
    await seedHabit(db, name: 'A');
    final b = await seedHabit(db, name: 'B');
    await seedHabit(db, name: 'C');

    await actions().archive(b.id);
    final archived = await sectionsWhere((s) => s.archived.isNotEmpty);
    expect(names(archived.scheduled), ['A', 'C']);
    expect(names(archived.archived), ['B']);

    await actions().restore(b.id);
    final restored = await sectionsWhere((s) => s.archived.isEmpty);
    expect(names(restored.scheduled), ['A', 'B', 'C']);
  });

  test('delete removes the habit from every section', () async {
    final a = await seedHabit(db, name: 'A');
    await seedHabit(db, name: 'B');
    await actions().delete(a.id);

    final sections = await sectionsWhere((s) => s.scheduled.length == 1);
    expect(names(sections.scheduled), ['B']);
    expect(sections.otherDays, isEmpty);
    expect(sections.archived, isEmpty);
    expect(await db.select(db.habits).get(), hasLength(2));
  });

  test('reorderToday moves B above A and keeps hidden X in place', () async {
    await seedHabit(db, name: 'A');
    await seedHabit(
      db,
      name: 'X',
      schedule: Schedule.fromWeekdays(const {DateTime.monday}),
    );
    await seedHabit(db, name: 'B');

    await actions().reorderToday(1, 0);
    expect(await storedOrder(), ['B', 'A', 'X']);

    final sections = await sectionsWhere(
      (s) => names(s.scheduled).first == 'B',
    );
    expect(names(sections.scheduled), ['B', 'A']);
    expect(names(sections.otherDays), ['X']);
  });

  test('reorderToday keeps the order of several hidden habits', () async {
    await seedHabit(db, name: 'Z', archived: true);
    await seedHabit(db, name: 'A');
    await seedHabit(
      db,
      name: 'X',
      schedule: Schedule.fromWeekdays(const {DateTime.monday}),
    );
    await seedHabit(db, name: 'B');
    await seedHabit(db, name: 'Y', startDate: today.plusDays(1));
    await seedHabit(db, name: 'C');

    // Move A to the end of today's list.
    await actions().reorderToday(0, 3);
    expect(await storedOrder(), ['Z', 'X', 'B', 'Y', 'C', 'A']);
  });
}
