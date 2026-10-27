import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/day_part.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_board.dart';

import '../../../helpers/check_in_fixtures.dart';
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

  group('todayBoardProvider', () {
    LocalDate oct(int day) => LocalDate(2026, 10, day);

    Future<TodayBoard> boardWhere(bool Function(TodayBoard) test) =>
        waitForData(container, todayBoardProvider, test);

    TodayHabit byName(TodayBoard board, String name) =>
        board.scheduled.firstWhere((h) => h.habit.name == name);

    test('lists scheduled habits with doneToday and streaks', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedHabit(db, name: 'Correr');
      await seedHabit(
        db,
        name: 'Fri',
        schedule: Schedule.fromWeekdays(const {DateTime.friday}),
      );
      await seedCheckIns(db, ler, [oct(13), oct(14), oct(15)]);

      final board = await boardWhere((b) => b.progress.done == 1);
      expect(names([for (final h in board.scheduled) h.habit]), [
        'Ler',
        'Correr',
      ]);
      expect(byName(board, 'Ler').doneToday, isTrue);
      expect(byName(board, 'Ler').streak.streak, 3);
      expect(byName(board, 'Correr').doneToday, isFalse);
      expect(byName(board, 'Correr').streak.streak, 0);
      expect(board.progress, const DailyProgress(done: 1, total: 2));
    });

    test('a toggle emits a new board with progress + 1', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedHabit(db, name: 'Correr');
      await boardWhere((b) => b.scheduled.length == 2);

      final next = boardWhere((b) => b.progress.done == 1);
      await container.read(checkInRepositoryProvider).toggle(ler.id, thursday);
      final board = await next;
      expect(byName(board, 'Ler').doneToday, isTrue);
      expect(byName(board, 'Ler').streak.streak, 1);
    });

    test('AC12: a schedule change recomputes the streak', () async {
      final habit = await seedHabit(db, name: 'Ler', startDate: oct(5));
      await seedCheckIns(db, habit, [oct(5), oct(7), oct(9), oct(12), oct(14)]);
      final daily = await boardWhere(
        (b) => b.scheduled.isNotEmpty && b.scheduled.single.streak.best == 3,
      );
      expect(daily.scheduled.single.streak.streak, 2);

      final next = boardWhere(
        (b) => b.scheduled.isEmpty || b.scheduled.single.streak.streak == 5,
      );
      await container
          .read(habitRepositoryProvider)
          .update(
            habit.id,
            name: 'Ler',
            icon: HabitIcon.defaultIcon,
            // Mon/Wed/Fri plus Thursday, so it stays scheduled today.
            schedule: Schedule.fromWeekdays(const {1, 3, 4, 5}),
          );
      final board = await next;
      expect(board.scheduled.single.streak.streak, 5);
    });

    test('AC19: archived scheduled days count as misses', () async {
      final habit = await seedHabit(db, name: 'Ler', startDate: oct(10));
      await seedCheckIns(db, habit, [for (var d = 10; d <= 14; d++) oct(d)]);
      final before = await boardWhere(
        (b) => b.scheduled.isNotEmpty && b.scheduled.single.streak.streak == 5,
      );
      expect(before.scheduled.single.streak.best, 5);

      final repository = container.read(habitRepositoryProvider);
      await repository.archive(habit.id);
      await boardWhere((b) => b.sections.archived.isNotEmpty);

      // Thursday 15 and Friday 16 pass while archived.
      todayController.add(oct(17));
      await boardWhere((b) => b.sections.archived.isNotEmpty);
      await repository.restore(habit.id);

      final after = await boardWhere((b) => b.scheduled.isNotEmpty);
      expect(after.scheduled.single.streak.streak, 0);
      expect(after.scheduled.single.streak.best, 5);
    });

    test('crossing midnight gives a board for the new date', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedCheckIn(db, ler, thursday);
      await boardWhere((b) => b.progress.done == 1);

      final next = boardWhere(
        (b) => b.scheduled.isNotEmpty && !b.scheduled.single.doneToday,
      );
      todayController.add(thursday.plusDays(1));
      final board = await next;
      expect(board.progress, const DailyProgress(done: 0, total: 1));
      expect(board.scheduled.single.streak.streak, 1);
    });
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
