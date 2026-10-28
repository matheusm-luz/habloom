import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';
import 'package:meta/meta.dart';

/// The tunable thresholds of the "Ponto de atenção" insight.
abstract final class InsightThresholds {
  /// Weeks before today that are looked at (today excluded).
  static const int lookbackWeeks = 8;

  /// Counted habit-days a (habit, weekday) pair needs to qualify.
  static const int minCountedDays = 3;

  /// Miss rate, in percent, a pair needs to qualify.
  static const int minMissPercent = 50;
}

/// The (habit, weekday) pair missed most in the lookback window.
@immutable
final class WeekdayInsight {
  const new({
    required this.habitId,
    required this.weekday,
    required this.counted,
    required this.missed,
  });

  final String habitId;

  /// ISO weekday, Monday = 1.
  final int weekday;

  /// Counted habit-days of the pair in the window.
  final int counted;

  /// Counted habit-days of the pair without a check-in.
  final int missed;

  /// Whether this pair's miss rate ranks above [other]'s: a higher rate,
  /// then more misses. Rates are compared by cross-multiplying.
  bool _ranksAbove(WeekdayInsight other) {
    final rate = missed * other.counted - other.missed * counted;
    return rate > 0 || (rate == 0 && missed > other.missed);
  }

  @override
  bool operator ==(Object other) =>
      other is WeekdayInsight &&
      other.habitId == habitId &&
      other.weekday == weekday &&
      other.counted == counted &&
      other.missed == missed;

  @override
  int get hashCode => Object.hash(habitId, weekday, counted, missed);

  @override
  String toString() =>
      'WeekdayInsight($habitId, weekday $weekday, $missed of $counted)';
}

/// The qualifying pair with the highest miss rate over the
/// [InsightThresholds.lookbackWeeks] weeks before [today], or `null`.
///
/// [habits] are the active habits in the user's order. Ties: more misses,
/// then the earlier habit, then the earlier weekday (Monday first).
WeekdayInsight? findWeekdayInsight({
  required List<TrackedHabit> habits,
  required LocalDate today,
}) {
  final first = today.minusDays(InsightThresholds.lookbackWeeks * 7);
  WeekdayInsight? best;
  for (final habit in habits) {
    final counted = List.filled(8, 0);
    final missed = List.filled(8, 0);
    for (var date = first; date.isBefore(today); date = date.plusDays(1)) {
      final tally = habit.tallyOn(date, today);
      counted[date.weekday] += tally.counted;
      missed[date.weekday] += tally.counted - tally.done;
    }
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      final pair = WeekdayInsight(
        habitId: habit.id,
        weekday: weekday,
        counted: counted[weekday],
        missed: missed[weekday],
      );
      final qualifies =
          pair.counted >= InsightThresholds.minCountedDays &&
          pair.missed * 100 >= InsightThresholds.minMissPercent * pair.counted;
      if (qualifies && (best == null || pair._ranksAbove(best))) best = pair;
    }
  }
  return best;
}
