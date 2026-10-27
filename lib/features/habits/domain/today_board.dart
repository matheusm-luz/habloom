import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';
import 'package:meta/meta.dart';

/// A habit in "Seus hábitos" with its check-in state for today and streak.
@immutable
final class TodayHabit {
  const new({
    required this.habit,
    required this.doneToday,
    required this.streak,
  });

  final Habit habit;
  final bool doneToday;
  final StreakStatus streak;

  @override
  bool operator ==(Object other) =>
      other is TodayHabit &&
      other.habit == habit &&
      other.doneToday == doneToday &&
      other.streak == streak;

  @override
  int get hashCode => Object.hash(habit, doneToday, streak);
}

/// Everything Today shows: the three sections, the scheduled habits with
/// their check-in state and streak, and the day's progress.
@immutable
final class TodayBoard {
  const new({
    required this.sections,
    required this.scheduled,
    required this.progress,
  });

  /// Builds the board for [today] from [sections] and the completed dates of
  /// each habit, keyed by habit id.
  factory from(
    TodaySections sections,
    Map<String, Set<LocalDate>> completedDates,
    LocalDate today,
  ) {
    final scheduled = [
      for (final habit in sections.scheduled)
        _todayHabit(habit, completedDates[habit.id] ?? const {}, today),
    ];
    return TodayBoard(
      sections: sections,
      scheduled: List.unmodifiable(scheduled),
      progress: DailyProgress(
        done: scheduled.where((h) => h.doneToday).length,
        total: scheduled.length,
      ),
    );
  }

  final TodaySections sections;

  /// [TodaySections.scheduled], in the same order.
  final List<TodayHabit> scheduled;

  final DailyProgress progress;

  static TodayHabit _todayHabit(
    Habit habit,
    Set<LocalDate> completed,
    LocalDate today,
  ) => TodayHabit(
    habit: habit,
    doneToday: completed.contains(today),
    streak: StreakCalculator.compute(
      startDate: habit.startDate,
      isScheduled: habit.isScheduledOn,
      completedDates: completed,
      today: today,
    ),
  );
}
