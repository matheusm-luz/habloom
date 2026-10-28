import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/features/metrics/domain/metrics_summary.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';
import 'package:habloom/features/metrics/domain/weekday_insight.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';
import 'package:meta/meta.dart';

/// One "Por hábito" row.
@immutable
final class MetricsHabitRow {
  const new({required this.habit, required this.percent, required this.streak});

  final Habit habit;

  /// The habit's rate in the selected period; `null` shows "—".
  final int? percent;

  /// The current streak, as on Today.
  final int streak;

  @override
  bool operator ==(Object other) =>
      other is MetricsHabitRow &&
      other.habit == habit &&
      other.percent == percent &&
      other.streak == streak;

  @override
  int get hashCode => Object.hash(habit, percent, streak);

  @override
  String toString() => 'MetricsHabitRow(${habit.id}, $percent%, $streak)';
}

/// The "Ponto de atenção" card: the habit missed most on [weekday].
@immutable
final class MetricsInsight {
  const new({required this.habit, required this.weekday});

  final Habit habit;

  /// ISO weekday, Monday = 1.
  final int weekday;

  @override
  bool operator ==(Object other) =>
      other is MetricsInsight &&
      other.habit == habit &&
      other.weekday == weekday;

  @override
  int get hashCode => Object.hash(habit, weekday);
}

/// Everything the Metrics tab shows for a period on [today].
@immutable
final class MetricsBoard {
  const new({
    required this.period,
    required this.today,
    required this.hasHabits,
    required this.summary,
    required this.rows,
    required this.insight,
  });

  /// Builds the board of [period] on [today].
  ///
  /// [habits] are the non-deleted habits in the user's order;
  /// [completedDates] the completed dates of each habit, keyed by habit id.
  /// Archived habits count in [summary] (their days before the archive date)
  /// but not in [rows] or [insight].
  factory from({
    required List<Habit> habits,
    required Map<String, Set<LocalDate>> completedDates,
    required LocalDate today,
    required MetricsPeriod period,
  }) {
    final tracked = [
      for (final habit in habits)
        TrackedHabit(
          id: habit.id,
          countsOn: habit.countsOn,
          completedDates: completedDates[habit.id] ?? const {},
        ),
    ];
    final summary = MetricsSummary.compute(
      habits: tracked,
      period: period,
      today: today,
    );

    final active = [
      for (var i = 0; i < habits.length; i++)
        if (!habits[i].isArchived) i,
    ];
    final rows = [
      for (final i in active)
        (
          index: i,
          row: MetricsHabitRow(
            habit: habits[i],
            percent: summary.byHabit[habits[i].id]!.percent,
            streak: StreakCalculator.compute(
              startDate: habits[i].startDate,
              isScheduled: habits[i].isScheduledOn,
              completedDates: tracked[i].completedDates,
              today: today,
            ).streak,
          ),
        ),
    ]..sort((a, b) => _compareRows(a.row, b.row) ?? a.index - b.index);

    final found = findWeekdayInsight(
      habits: [for (final i in active) tracked[i]],
      today: today,
    );

    return MetricsBoard(
      period: period,
      today: today,
      hasHabits: habits.isNotEmpty,
      summary: summary,
      rows: List.unmodifiable([for (final r in rows) r.row]),
      insight: found == null
          ? null
          : MetricsInsight(
              habit: habits.firstWhere((h) => h.id == found.habitId),
              weekday: found.weekday,
            ),
    );
  }

  final MetricsPeriod period;
  final LocalDate today;

  /// Whether there is at least one non-deleted habit (archived included).
  final bool hasHabits;

  /// The tiles and the chart, over every non-deleted habit.
  final MetricsSummary summary;

  /// Active habits, highest rate first, empty rates last, ties in the
  /// user's order.
  final List<MetricsHabitRow> rows;

  /// The insight over the active habits, if a pair qualifies.
  final MetricsInsight? insight;

  /// Rate descending with `null` last; `null` when the rates are equal so
  /// the caller falls back to the input order (List.sort is not stable).
  static int? _compareRows(MetricsHabitRow a, MetricsHabitRow b) {
    final (pa, pb) = (a.percent, b.percent);
    if (pa == pb) return null;
    if (pa == null) return 1;
    if (pb == null) return -1;
    return pb - pa;
  }
}
