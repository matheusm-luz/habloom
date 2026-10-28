import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_detail.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/metrics/domain/habit_stats.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';
import 'package:habloom/features/metrics/domain/weekly_done_series.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

void main() {
  final instant = DateTime.utc(2026, 10);
  // Thursday.
  final today = LocalDate(2026, 10, 15);

  Habit habit({
    Schedule schedule = const DailySchedule(),
    bool archived = false,
  }) => Habit(
    id: 'h',
    name: 'Ler',
    icon: HabitIcon.defaultIcon,
    schedule: schedule,
    startDate: LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
    archivedAt: archived ? instant : null,
  );

  final completed = {
    LocalDate(2026, 9, 30), // Before the start date.
    LocalDate(2026, 10, 5),
    LocalDate(2026, 10, 7),
    LocalDate(2026, 10, 12),
    LocalDate(2026, 10, 13), // Tuesday.
    LocalDate(2026, 10, 14),
  };

  test('wires streak, stats, grid and weeks from the same inputs', () {
    final h = habit(schedule: Schedule.fromWeekdays(const {1, 3, 5}));
    final editable = {today.minusDays(1)};
    final detail = HabitDetail.from(
      h,
      completed,
      today,
      editableDates: editable,
    );

    expect(detail.habit, h);
    expect(detail.today, today);
    expect(
      detail.streak,
      StreakCalculator.compute(
        startDate: h.startDate,
        isScheduled: h.isScheduledOn,
        completedDates: completed,
        today: today,
      ),
    );
    expect(
      detail.stats,
      HabitStats.compute(
        startDate: h.startDate,
        isScheduled: h.isScheduledOn,
        completedDates: completed,
        today: today,
      ),
    );
    expect(
      detail.grid,
      recentWeeksGrid(
        startDate: h.startDate,
        isScheduled: h.isScheduledOn,
        completedDates: completed,
        today: today,
      ),
    );
    expect(
      detail.weeks,
      weeklyDoneSeries(
        startDate: h.startDate,
        isScheduled: h.isScheduledOn,
        completedDates: completed,
        today: today,
      ),
    );
    expect(detail.editableDates, editable);
    expect(detail.stats.timesDone, 4);
  });

  test('doneToday reflects today in the completed set', () {
    final h = habit();
    expect(
      HabitDetail.from(
        h,
        completed,
        today,
        editableDates: const <LocalDate>{},
      ).doneToday,
      isFalse,
    );
    expect(
      HabitDetail.from(
        h,
        {...completed, today},
        today,
        editableDates: const <LocalDate>{},
      ).doneToday,
      isTrue,
    );
  });

  test('readOnly is true only for archived habits', () {
    expect(
      HabitDetail.from(
        habit(),
        const <LocalDate>{},
        today,
        editableDates: const <LocalDate>{},
      ).readOnly,
      isFalse,
    );
    expect(
      HabitDetail.from(
        habit(archived: true),
        const <LocalDate>{},
        today,
        editableDates: const <LocalDate>{},
      ).readOnly,
      isTrue,
    );
  });
}
