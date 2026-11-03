import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_planner.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

import '../../../helpers/fake_clock.dart';

void main() {
  // Tuesday 2026-11-03 09:00; the horizon is 3 … 16 Nov.
  final clock = FakeClock(DateTime(2026, 11, 3, 9));
  final created = DateTime.utc(2026, 10, 1, 12);
  const evening = LocalTime(21, 0);

  Habit habit({
    String id = 'h1',
    String name = 'Ler',
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    LocalTime? reminder = LocalTime.defaultReminder,
    bool archived = false,
    int sortOrder = 0,
  }) => Habit(
    id: id,
    name: name,
    icon: HabitIcon.reading,
    schedule: schedule,
    startDate: startDate ?? LocalDate(2026, 10, 1),
    sortOrder: sortOrder,
    createdAt: created,
    updatedAt: created,
    archivedAt: archived ? created : null,
    reminderTime: reminder,
  );

  List<PlannedReminder> plan(
    List<Habit> habits, {
    Map<String, Set<LocalDate>> completed = const {},
    DateTime? now,
    int horizonDays = 14,
    int maxTotal = 300,
  }) => planReminders(
    habits: habits,
    completedDates: completed,
    now: now ?? clock.now(),
    horizonDays: horizonDays,
    maxTotal: maxTotal,
  );

  List<LocalDate> days(int from, int to, {int month = 11}) => [
    for (var d = from; d <= to; d++) LocalDate(2026, month, d),
  ];

  group('dates and times (AC3, AC5)', () {
    test('Mon/Wed/Fri at 08:00 gives exactly the coming Mon/Wed/Fri', () {
      final reminders = plan([
        habit(schedule: Schedule.fromWeekdays(const {1, 3, 5})),
      ]);
      expect(reminders.map((r) => r.date), [
        for (final d in [4, 6, 9, 11, 13, 16]) LocalDate(2026, 11, d),
      ]);
      expect(reminders.map((r) => r.time).toSet(), {LocalTime.defaultReminder});
    });

    test('daily at 08:00 skips today because 08:00 has passed', () {
      expect(plan([habit()]).map((r) => r.date), days(4, 16));
    });

    test('daily at 21:00 includes today', () {
      expect(plan([habit(reminder: evening)]).map((r) => r.date), days(3, 16));
    });

    test('a reminder exactly at now skips today', () {
      final reminders = plan([
        habit(reminder: evening),
      ], now: DateTime(2026, 11, 3, 21));
      expect(reminders.first.date, LocalDate(2026, 11, 4));
    });

    test('a reminder later in the current minute is still today', () {
      final reminders = plan([
        habit(reminder: evening),
      ], now: DateTime(2026, 11, 3, 20, 59, 30));
      expect(reminders.first.date, LocalDate(2026, 11, 3));
    });

    test('nothing before the start date', () {
      final reminders = plan([habit(startDate: LocalDate(2026, 11, 10))]);
      expect(reminders.map((r) => r.date), days(10, 16));
    });

    test('a habit created today with a reminder later today fires today', () {
      final reminders = plan([
        habit(startDate: LocalDate(2026, 11, 3), reminder: evening),
      ]);
      expect(reminders.first.date, LocalDate(2026, 11, 3));
    });

    test('a checked date is skipped', () {
      final reminders = plan(
        [habit()],
        completed: {
          'h1': {LocalDate(2026, 11, 6)},
        },
      );
      expect(reminders.map((r) => r.date), [...days(4, 5), ...days(7, 16)]);
    });

    test('reminder off gives none', () {
      expect(plan([habit(reminder: null)]), isEmpty);
    });

    test('an archived habit gives none', () {
      expect(plan([habit(archived: true)]), isEmpty);
    });

    test('a habit absent from the input (deleted) gives none', () {
      final reminders = plan([habit(id: 'h2')]);
      expect(reminders.where((r) => r.habitId == 'h1'), isEmpty);
    });

    test('respects the horizon', () {
      final reminders = plan([habit(reminder: evening)], horizonDays: 3);
      expect(reminders.map((r) => r.date), days(3, 5));
    });

    test('maxTotal keeps the nearest date-times across habits', () {
      final reminders = plan([
        habit(),
        habit(id: 'h2', name: 'Correr', reminder: evening, sortOrder: 1),
      ], maxTotal: 5);
      expect(reminders.map((r) => (r.habitId, r.date)), [
        ('h2', LocalDate(2026, 11, 3)),
        ('h1', LocalDate(2026, 11, 4)),
        ('h2', LocalDate(2026, 11, 4)),
        ('h1', LocalDate(2026, 11, 5)),
        ('h2', LocalDate(2026, 11, 5)),
      ]);
    });

    test('same date and time follow the habit order', () {
      final reminders = plan([
        habit(id: 'h2', sortOrder: 1),
        habit(),
      ], horizonDays: 2);
      expect(reminders.map((r) => r.habitId), ['h1', 'h2']);
    });

    test('a horizon across month and year end is continuous', () {
      final reminders = plan([habit()], now: DateTime(2026, 12, 25, 9));
      expect(reminders.map((r) => r.date), [
        for (var i = 1; i <= 13; i++) LocalDate(2026, 12, 25).plusDays(i),
      ]);
      expect(reminders.last.date, LocalDate(2027, 1, 7));
    });

    test('the title is the habit name', () {
      final reminders = plan([habit(name: 'Caminhar 15 minutos')]);
      expect(reminders.map((r) => r.title).toSet(), {'Caminhar 15 minutos'});
    });
  });

  group('body (AC4)', () {
    // Daily since 1 Oct, checked every day through [lastChecked].
    Map<String, Set<LocalDate>> checkedThrough(LocalDate lastChecked) => {
      'h1': {
        for (
          var d = LocalDate(2026, 10, 1);
          !d.isAfter(lastChecked);
          d = d.plusDays(1)
        )
          d,
      },
    };

    void expectBodiesFollowStreaks(
      Habit habit,
      Map<String, Set<LocalDate>> completed,
    ) {
      final reminders = plan([habit], completed: completed);
      expect(reminders, isNotEmpty);
      for (final reminder in reminders) {
        final atRisk = StreakCalculator.compute(
          startDate: habit.startDate,
          isScheduled: habit.isScheduledOn,
          completedDates: completed[habit.id] ?? const {},
          today: reminder.date,
        ).atRisk;
        expect(
          reminder.body,
          atRisk ? ReminderBody.atRisk : ReminderBody.normal,
          reason: '${reminder.date}',
        );
      }
    }

    test('missed yesterday: at risk until the shield is used up', () {
      // 32 days in a row (growing shield, 3 misses), then 2 Nov missed.
      final completed = checkedThrough(LocalDate(2026, 11, 1));
      final reminders = plan([habit(reminder: evening)], completed: completed);
      final bodies = {for (final r in reminders) r.date: r.body};
      expect(bodies[LocalDate(2026, 11, 3)], ReminderBody.atRisk);
      expect(bodies[LocalDate(2026, 11, 4)], ReminderBody.atRisk);
      // 2, 3 and 4 Nov missed: the streak is 0, nothing left to risk.
      expect(bodies[LocalDate(2026, 11, 5)], ReminderBody.normal);
      expect(bodies[LocalDate(2026, 11, 16)], ReminderBody.normal);
      expectBodiesFollowStreaks(habit(reminder: evening), completed);
    });

    test('never checked: always normal', () {
      final reminders = plan([habit(reminder: evening)]);
      expect(reminders.map((r) => r.body).toSet(), {ReminderBody.normal});
    });

    test('checked yesterday, no miss: today normal', () {
      final completed = checkedThrough(LocalDate(2026, 11, 2));
      final reminders = plan([habit(reminder: evening)], completed: completed);
      expect(reminders.first.date, LocalDate(2026, 11, 3));
      expect(reminders.first.body, ReminderBody.normal);
      expectBodiesFollowStreaks(habit(reminder: evening), completed);
    });

    test('Mon/Wed/Fri with a missed Monday: Wednesday at risk', () {
      final mwf = habit(
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
        startDate: LocalDate(2026, 10, 5),
      );
      final completed = {
        'h1': {
          for (var d = LocalDate(2026, 10, 5); d.day != 31; d = d.plusDays(1))
            if (mwf.isScheduledOn(d)) d,
        },
      };
      final reminders = plan([mwf], completed: completed);
      expect(reminders.first.date, LocalDate(2026, 11, 4));
      expect(reminders.first.body, ReminderBody.atRisk);
      // 2 and 4 Nov missed: a sprouting shield (2 misses) is used up.
      expect(reminders[1].body, ReminderBody.normal);
      expectBodiesFollowStreaks(mwf, completed);
    });

    test('shield exhausted (streak 0): normal', () {
      // 6 days in a row, then 31 Oct and 1 Nov missed: the shield is used up.
      final completed = {
        'h1': {for (var d = 25; d <= 30; d++) LocalDate(2026, 10, d)},
      };
      final reminders = plan([habit(reminder: evening)], completed: completed);
      expect(reminders.map((r) => r.body).toSet(), {ReminderBody.normal});
    });
  });
}
