import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/metrics/domain/habit_stats.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';
import 'package:habloom/features/metrics/domain/weekly_done_series.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';
import 'package:meta/meta.dart';

/// Everything the Habit detail screen shows for one habit on [today].
@immutable
final class HabitDetail {
  const new({
    required this.habit,
    required this.today,
    required this.doneToday,
    required this.streak,
    required this.stats,
    required this.grid,
    required this.weeks,
    required this.editableDates,
  });

  /// Builds the detail of [habit] on [today] from its [completed] dates.
  /// [editableDates] are the dates the user may toggle (spec 002 window).
  factory from(
    Habit habit,
    Set<LocalDate> completed,
    LocalDate today, {
    required Set<LocalDate> editableDates,
  }) => HabitDetail(
    habit: habit,
    today: today,
    doneToday: completed.contains(today),
    streak: StreakCalculator.compute(
      startDate: habit.startDate,
      isScheduled: habit.isScheduledOn,
      completedDates: completed,
      today: today,
    ),
    stats: HabitStats.compute(
      startDate: habit.startDate,
      isScheduled: habit.isScheduledOn,
      completedDates: completed,
      today: today,
    ),
    grid: recentWeeksGrid(
      startDate: habit.startDate,
      isScheduled: habit.isScheduledOn,
      completedDates: completed,
      today: today,
    ),
    weeks: weeklyDoneSeries(
      startDate: habit.startDate,
      isScheduled: habit.isScheduledOn,
      completedDates: completed,
      today: today,
    ),
    editableDates: Set.unmodifiable(editableDates),
  );

  final Habit habit;
  final LocalDate today;
  final bool doneToday;
  final StreakStatus streak;
  final HabitStats stats;

  /// The last 6 weeks, Monday first, in row order.
  final List<DayCell> grid;

  /// The last 8 weeks, oldest first.
  final List<WeekDone> weeks;

  final Set<LocalDate> editableDates;

  /// Archived habits keep their history but cannot be edited.
  bool get readOnly => habit.isArchived;
}
