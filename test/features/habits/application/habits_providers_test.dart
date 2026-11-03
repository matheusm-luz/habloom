import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/day_part.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_detail.dart';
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

  test('habitsProvider emits a changed reminder', () async {
    final ler = await seedHabit(db, name: 'Ler');
    await waitForData(container, habitsProvider, (h) => h.length == 1);

    final next = waitForData(
      container,
      habitsProvider,
      (h) => h.single.reminderTime != null,
    );
    await container
        .read(habitRepositoryProvider)
        .update(
          ler.id,
          name: ler.name,
          icon: ler.icon,
          schedule: ler.schedule,
          reminderTime: const LocalTime(7, 30),
        );
    expect((await next).single.reminderTime, const LocalTime(7, 30));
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
            reminderTime: null,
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

  group('habitDetailProvider', () {
    LocalDate oct(int day) => LocalDate(2026, 10, day);

    Future<HabitDetail?> detailWhere(
      String id,
      bool Function(HabitDetail? detail) test,
    ) => waitForData(container, habitDetailProvider(id), test);

    test('emits the detail of a seeded habit', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedCheckIns(db, ler, [oct(13), oct(14)]);

      final detail = await detailWhere(
        ler.id,
        (d) => d != null && d.stats.timesDone == 2,
      );
      expect(detail!.habit.name, 'Ler');
      expect(detail.today, thursday);
      expect(detail.doneToday, isFalse);
      expect(detail.streak.streak, 2);
      expect(detail.grid, hasLength(42));
      expect(detail.weeks, hasLength(8));
      expect(detail.editableDates, {
        for (var i = 0; i <= 7; i++) thursday.minusDays(i),
      });
    });

    test('is null for an unknown id', () async {
      expect(await detailWhere('missing', (d) => d == null), isNull);
    });

    test('becomes null after the habit is deleted', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await detailWhere(ler.id, (d) => d != null);

      final deleted = detailWhere(ler.id, (d) => d == null);
      await container.read(habitRepositoryProvider).softDelete(ler.id);
      expect(await deleted, isNull);
    });

    test('AC10: emits again after a past-day toggle', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedCheckIns(db, ler, [oct(13), oct(14)]);
      await detailWhere(ler.id, (d) => d != null && d.stats.timesDone == 2);

      final next = detailWhere(
        ler.id,
        (d) => d != null && d.stats.timesDone == 3,
      );
      await container
          .read(checkInActionsProvider.notifier)
          .toggle(ler, thursday.minusDays(3));
      final detail = await next;
      // 12, 13 and 14 October in a row.
      expect(detail!.streak.streak, 3);
      expect(detail.streak.best, 3);
    });

    test('emits the new name after a rename', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await detailWhere(ler.id, (d) => d != null);

      final next = detailWhere(ler.id, (d) => d?.habit.name == 'Ler mais');
      await container
          .read(habitRepositoryProvider)
          .update(
            ler.id,
            name: 'Ler mais',
            icon: ler.icon,
            schedule: ler.schedule,
            reminderTime: ler.reminderTime,
          );
      expect((await next)!.habit.name, 'Ler mais');
    });

    test('AC12: crossing midnight shifts today and the window', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedCheckIn(db, ler, thursday);
      await detailWhere(ler.id, (d) => d != null && d.doneToday);

      final friday = thursday.plusDays(1);
      final next = detailWhere(ler.id, (d) => d != null && d.today == friday);
      todayController.add(friday);
      final detail = await next;
      expect(detail!.doneToday, isFalse);
      expect(detail.streak.streak, 1);
      expect(detail.editableDates, contains(friday));
      expect(detail.editableDates, isNot(contains(oct(8))));
      expect(detail.editableDates, contains(oct(9)));
    });

    test('an archived habit has no editable dates', () async {
      final old = await seedHabit(db, name: 'Old', archived: true);
      final detail = await detailWhere(old.id, (d) => d != null);
      expect(detail!.readOnly, isTrue);
      expect(detail.editableDates, isEmpty);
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
