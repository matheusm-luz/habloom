import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/day_part.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late StreamController<LocalDate> todayController;
  late ProviderContainer container;
  final thursday = LocalDate(2026, 10, 15);

  setUp(() {
    db = createTestDatabase();
    todayController = StreamController<LocalDate>.broadcast();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 10, 15, 9))),
        // The midnight ticker itself is covered by today_provider_test.dart.
        todayProvider.overrideWith((ref) async* {
          yield thursday;
          yield* todayController.stream;
        }),
      ],
    );
  });
  tearDown(() async {
    await todayController.close();
    await db.close();
  });

  List<String> names(List<Habit> habits) => [for (final h in habits) h.name];

  test('habitsProvider emits seeded habits in order and updates', () async {
    await seedHabit(db, name: 'A');
    await seedHabit(db, name: 'B');
    final first = await waitForData(
      container,
      habitsProvider,
      (habits) => habits.length == 2,
    );
    expect(names(first), ['A', 'B']);

    final listening = waitForData(
      container,
      habitsProvider,
      (habits) => habits.length == 3,
    );
    await seedHabit(db, name: 'C', archived: true);
    expect(names(await listening), ['A', 'B', 'C']);
  });

  test('todaySectionsProvider splits habits for today', () async {
    await seedHabit(db, name: 'Daily');
    await seedHabit(
      db,
      name: 'Fri',
      schedule: Schedule.fromWeekdays(const {DateTime.friday}),
    );
    await seedHabit(db, name: 'Old', archived: true);

    final sections = await waitForData(
      container,
      todaySectionsProvider,
      (s) => s.scheduled.length + s.otherDays.length + s.archived.length == 3,
    );
    expect(names(sections.scheduled), ['Daily']);
    expect(names(sections.otherDays), ['Fri']);
    expect(names(sections.archived), ['Old']);
  });

  test('todaySectionsProvider re-evaluates when the date changes', () async {
    await seedHabit(
      db,
      name: 'Thu',
      schedule: Schedule.fromWeekdays(const {DateTime.thursday}),
    );
    await seedHabit(
      db,
      name: 'Fri',
      schedule: Schedule.fromWeekdays(const {DateTime.friday}),
    );
    final onThursday = await waitForData(
      container,
      todaySectionsProvider,
      (s) => s.scheduled.isNotEmpty,
    );
    expect(names(onThursday.scheduled), ['Thu']);

    final onFriday = waitForData(
      container,
      todaySectionsProvider,
      (s) => names(s.scheduled).contains('Fri'),
    );
    todayController.add(thursday.plusDays(1));
    expect(names((await onFriday).scheduled), ['Fri']);
  });

  test('habitProvider emits the habit, then null after deletion', () async {
    final habit = await seedHabit(db, name: 'Ler');
    expect(
      await waitForData(container, habitProvider(habit.id), (h) => h != null),
      habit,
    );

    final deleted = waitForData(
      container,
      habitProvider(habit.id),
      (h) => h == null,
    );
    await container.read(habitRepositoryProvider).softDelete(habit.id);
    expect(await deleted, isNull);
  });

  test('dayPartProvider changes at 12:00', () {
    fakeAsync((async) {
      final clock = FakeClock(DateTime(2026, 10, 15, 11, 59));
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(clock)],
      );
      final parts = <DayPart>[];
      container.listen(dayPartProvider, (_, next) {
        if (next case AsyncData(:final value)) parts.add(value);
      }, fireImmediately: true);
      async.flushMicrotasks();
      expect(parts, [DayPart.morning]);

      clock.advance(const Duration(minutes: 1));
      async.elapse(const Duration(minutes: 1));
      expect(parts, [DayPart.morning, DayPart.afternoon]);
      container.dispose();
    });
  });
}
